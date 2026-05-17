#include "jamendoapi.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QDebug>
#include <QUrl>
#include <QSslConfiguration>
#include <QSslSocket>

static const QString JAMENDO_CLIENT_ID = QStringLiteral("e464e703");
static const QString JAMENDO_BASE_URL = QStringLiteral("https://api.jamendo.com/v3.0");

JamendoApi::JamendoApi(QObject *parent) : QObject(parent),
        m_loading(false),
        m_requestCounter(0),
        m_currentReply(nullptr) {
    qDebug() << "JamendoApi created";

    m_networkManager = new QNetworkAccessManager(this);
    m_searchTimer = new QTimer(this);
    m_searchTimer->setSingleShot(true);

    connect(m_searchTimer, &QTimer::timeout, this, [this]() {
        if (!m_pendingQuery.isEmpty()) {
            makeRequest(m_pendingQuery);
            m_pendingQuery.clear();
        }
    });

    m_timeoutTimer = new QTimer(this);
    m_timeoutTimer->setSingleShot(true);

    connect(m_timeoutTimer, &QTimer::timeout, this, [this]() {
        qWarning() << "Jamendo request timeout";

        if (m_currentReply) {
//            m_currentReply->disconnect();
            m_currentReply->abort();
//            m_currentReply->deleteLater();
            m_currentReply = nullptr;
        }

        setLoading(false);
        emit errorOccurred("Request timeout");
    });
}


JamendoApi::~JamendoApi() {
    if (m_currentReply) {
//        m_currentReply->disconnect();
//        m_currentReply->abort();
        m_currentReply->deleteLater();
        m_currentReply = nullptr;
    }
}

void JamendoApi::setLoading(bool loading) {
    if (m_loading != loading) {
        m_loading = loading;
        emit loadingChanged();
    }
}


void JamendoApi::getPopularTracks(int page, int limit){
    if (limit <=0) limit =20;

    const int offset = page * limit;

    QString url = JAMENDO_BASE_URL +
        "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
        "&format=json" +
        "&limit=" + QString::number(limit) +
        "&offset=" + QString::number(offset) +
        "&include=musicinfo+stats";

    makeRequest(url);
}



void JamendoApi::getNewTracks(int page, int limit) {
    Q_UNUSED(page)
    Q_UNUSED(limit)
    getPopularTracks(page, limit);
}


void JamendoApi::getTracks(int page, int limit) {
    if (limit <=0) limit =20;
    QStringList genres = {
        "rock", "pop", "electronic", "jazz", "lofi",
        "chillout", "ambient", "metal", "classical", "indie"
    };
    QString randomTag = genres.at(qrand() % genres.size());

    int randomOffset = qrand() % 200;

    QString url = JAMENDO_BASE_URL +
        "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
        "&format=json" +
        "&limit=" + QString::number(limit) +
        "&offset=" + QString::number(randomOffset) +
        "&tags=" + randomTag +
        "&include=musicinfo+stats" +
        "&order=popularity_week";

    makeRequest(url);
}



void JamendoApi::getTracksOffset(int offset, int limit) {
    if (m_loading) return;

    qDebug() << "C++: getTracksOffset ENTERED | offset:" << offset << "limit:" << limit;

    if (limit <=0) limit =20;
    if (offset <0) offset =0;

    int finalOffset = offset;
    QString order = QStringLiteral("popularity_total");

    if (offset <= 0) {
        finalOffset = qrand() % 180;

        QStringList orders = {
            QStringLiteral("popularity_week"),
            QStringLiteral("popularity_month"),
            QStringLiteral("buzzrate"),
            QStringLiteral("fuzzentitle")
        };
        order = orders.at(qrand() % orders.size());

        qDebug() << "C++: Randomizing initial view. Offset:" << finalOffset << "Order:" << order;
    } else {
        order = QStringLiteral("popularity_total");
        finalOffset = offset;
    }

    QString url = JAMENDO_BASE_URL +
        "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
        "&format=json" +
        "&limit=" + QString::number(limit) +
        "&offset=" + QString::number(finalOffset) +
        "&include=musicinfo+stats" +
        "&order=" + order;

    makeRequest(url);
}


void JamendoApi::searchTracks(const QString &query, int page, int limit) {
    const QString trimmed = query.trimmed();

    if (trimmed.isEmpty()) return;
    if (limit <=0) limit =15;

    const int offset = page * limit;
    const QString encodedQuery = QUrl::toPercentEncoding(trimmed);

    m_pendingQuery = JAMENDO_BASE_URL +
            "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
            "&format=json" +
            "&limit=" + QString::number(limit) +
            "&offset=" + QString::number(offset) +
            "&namesearch=" + encodedQuery +
            "&include=musicinfo+stats" +
            "&order=relevance";

    m_searchTimer->stop();
    m_searchTimer->start(400);
}



void JamendoApi::searchTracksOffset(const QString &query, int offset, int limit) {
    const QString trimmed = query.trimmed();

    if (trimmed.isEmpty()) return;
    if (limit <=0) limit =15;
    if (offset <0) offset =0;

    const QString encodedQuery = QUrl::toPercentEncoding(trimmed);

    m_pendingQuery = JAMENDO_BASE_URL +
        "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
        "&format=json" +
        "&limit=" + QString::number(limit) +
        "&offset=" + QString::number(offset) +
        "&namesearch=" + encodedQuery +
        "&include=musicinfo+stats" +
        "&order=relevance";

    m_searchTimer->stop();
    m_searchTimer->start(400);
}

void JamendoApi::makeRequest(const QString &url) {
    if (url.isEmpty()) return;

    if (m_loading && m_currentReply) {
        qDebug() << "C++: Request ongoing, resetting actively.";
    }

    reset();
    setLoading(true);

    m_timeoutTimer->stop();
    m_requestCounter++;
    const int requestId = m_requestCounter;

    setLoading(true);

    QNetworkRequest request{QUrl(url)};

    request.setHeader(QNetworkRequest::UserAgentHeader, "Mozilla/5.0");
    request.setAttribute(QNetworkRequest::FollowRedirectsAttribute, true);

    QSslConfiguration sslConfig = QSslConfiguration::defaultConfiguration();
    sslConfig.setProtocol(QSsl::TlsV1_2OrLater);
    request.setSslConfiguration(sslConfig);

    qDebug() << "C++: [ID:" << requestId << "] Sending request to:" << url;

    m_currentReply = m_networkManager->get(request);

    connect(m_currentReply, &QNetworkReply::finished, this, [this, requestId]() {
        if (requestId != m_requestCounter) return;

        m_timeoutTimer->stop();
        setLoading(false);

        if (m_currentReply->error() != QNetworkReply::NoError && m_currentReply->error() != QNetworkReply::OperationCanceledError) {
            qWarning() << "C++: Error on ID" << requestId << ":" << m_currentReply->errorString();
            emit errorOccurred(m_currentReply->errorString());
        } else if (m_currentReply->error() == QNetworkReply::NoError) {
            QByteArray data = m_currentReply->readAll();
            emit tracksReceived(parseTracks(data));
        }

        m_currentReply->deleteLater();
        m_currentReply = nullptr;
    });

    m_timeoutTimer->start(20000);
}


void JamendoApi::reset() {
    m_requestCounter++;
    qDebug() << "JamendoApi reset, new counter=" << m_requestCounter;
    m_cache.clear();

    if (m_timeoutTimer) m_timeoutTimer->stop();
    if (m_searchTimer) m_searchTimer->stop();

    if (m_currentReply) {
        m_currentReply->disconnect();
        m_currentReply->abort();
        m_currentReply->deleteLater();
        m_currentReply = nullptr;
    }
    setLoading(false);
    m_pendingQuery.clear();
}



QVariantList JamendoApi::parseTracks(const QByteArray &data){
    QVariantList tracks;

    if (data.isEmpty()) {
        qWarning() << "Jamendo: empty response";
        return tracks;
    }

    QJsonParseError err;

    const QJsonDocument doc = QJsonDocument::fromJson(data, &err);

    if (err.error != QJsonParseError::NoError) {
        qWarning() << "Jamendo JSON parse error at offset"<< err.offset << ":" << err.errorString(); qWarning() << "Jamendo response tail:" << data.right(qMin(200, data.size()));
        return tracks;
    }

    if (!doc.isObject()){
        qWarning() << "Jamendo: JSON root is not object";
        return tracks;
    }

    const QJsonObject root = doc.object();
    const QJsonObject headers = root.value("headers").toObject();
    const QString status = headers.value("status").toString();

    if (status != "success") {
        const int code = headers.value("code").toInt();
        const QString msg = headers.value("error_message").toString();
        qWarning() << "Jamendo API error:" << code << msg;
        return tracks;
    }

    const QJsonArray results = root.value("results").toArray();
    qDebug() << "Jamendo results count:" << results.size();

    for (const QJsonValue &v : results) {
        const QJsonObject o = v.toObject();
        QVariantMap t;

        t["trackId"] = o.value("id").toVariant().toString();
        t["title"] = o.value("name").toString();
        t["artist"] = o.value("artist_name").toString();
        t["album"] = o.value("album_name").toString();

        QString cover = o.value("album_image").toString();
        if (cover.isEmpty()) cover = o.value("image").toString();
        t["coverUrl"] = cover;

        t["duration"] = o.value("duration").toInt() * 1000;

        const QJsonObject musicinfo = o.value("musicinfo").toObject();
        const QJsonObject tags = musicinfo.value("tags").toObject();
        QJsonArray genres = tags.value("genres").toArray();

        t["genre"] = !genres.isEmpty() ? genres.at(0).toString() : "";

        QJsonArray instrumentalTags = tags.value("vartags").toArray();
        QStringList allTags;
        for(auto val : instrumentalTags) allTags << val.toString();
        t["all_tags"] = allTags.join(",");

        qDebug() << "------------------------------------";
        qDebug() << "PARSED TRACK DATA:";
        qDebug() << "Title: " << t["title"].toString();
        qDebug() << "Genre: " << t["genre"].toString();
        qDebug() << "Tags:  " << t["all_tags"].toString();
        qDebug() << "------------------------------------";

        QString audioUrl = o.value("audio").toString();
        t["url"] = audioUrl;
        t["source"] = "jamendo";
        qDebug() << "Jamendo track:" << t["title"] << "audio URL:" << audioUrl;

        tracks.append(t);
    }

    return tracks;
}


void JamendoApi::fetchSmartRecommendations(const QString &genre, const QString &tags) {
    if (m_loading) return;

    QStringList tagList = tags.split(",", QString::SkipEmptyParts);
    QString finalGenre = genre.trimmed().isEmpty() ? "pop" : genre.toLower();
    int randomOffset = qrand() % 50;
    QString order = (qrand() % 2 == 0) ? "popularity_month" : "popularity_week";

    QString url = JAMENDO_BASE_URL +
            "/tracks/?client_id=" + JAMENDO_CLIENT_ID +
            "&format=json" +
            "&limit=20" +
            "&offset=" + QString::number(randomOffset) +
            "&tags=" + finalGenre +
            "&order=" + order +
            "&include=musicinfo+stats";

    qDebug() << "C++: Fetching smart recommendations for:" << finalGenre;
    makeRequest(url);
}
