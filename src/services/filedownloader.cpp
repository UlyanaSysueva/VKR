#include "filedownloader.h"
#include <QDebug>
#include <QDir>
#include <QTimer>
#include <QFile>
#include <QStandardPaths>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QUrl>
#include <QSslConfiguration>
#include <QSslSocket>
#include <QJsonObject>
#include <QJsonDocument>
#include <QDateTime>
#include <QRegExp>
#include <QFileInfo>

FileDownloader::FileDownloader(QObject *parent) : QObject(parent), m_networkManager(new QNetworkAccessManager(this)) {}

QString FileDownloader::downloadDir() const {
    QString dir = QStandardPaths::writableLocation(QStandardPaths::MusicLocation) + "/MAurora";
    QDir().mkpath(dir);
    return dir;
}

bool FileDownloader::isDownloaded(const QString &trackId) const {
    if (trackId.isEmpty()) return false;

    QFile metaFile(downloadDir() + "/" + trackId + ".json");
    QFile audioFile(downloadDir() + "/" + trackId + ".mp3");

    return metaFile.exists() && audioFile.exists();
}



QString FileDownloader::localPath(const QString &trackId) const {
    if (trackId.isEmpty()) return QString();

    QString directPath = downloadDir() + "/" + trackId + ".mp3";
    if (QFile::exists(directPath)) {
        return directPath;
    }

    QDir dir(downloadDir());
    QStringList files = dir.entryList(QStringList() << "*.json", QDir::Files, QDir::Name);

    for (const QString &metaName : files) {
        QFile metaFile(downloadDir() + "/" + metaName);
        if (!metaFile.open(QIODevice::ReadOnly)) {
            continue;
        }

        QJsonParseError parseError;
        QJsonDocument doc = QJsonDocument::fromJson(metaFile.readAll(), &parseError);
        metaFile.close();

        if (parseError.error != QJsonParseError::NoError || !doc.isObject()) {
            continue;
        }

        QJsonObject obj = doc.object();
        if (obj.value("trackId").toString() != trackId) {
            continue;
        }

        QFileInfo info(metaName);
        QString mp3Path = downloadDir() + "/" + info.completeBaseName() + ".mp3";
        if (QFile::exists(mp3Path)) {
            return mp3Path;
        }
    }
    return QString();
}



QString FileDownloader::getSafeFileName(const QString &artist, const QString &title) const {
    QRegExp rx("[^a-zA-Zа-яА-Я0-9\\s\\-_]");

    QString safeArtist = artist;
    QString safeTitle = title;

    safeArtist = safeArtist.replace(rx, "").trimmed();
    safeTitle = safeTitle.replace(rx, "").trimmed();

    if (safeArtist.isEmpty()) safeArtist = "Неизвестный исполнитель";
    if (safeTitle.isEmpty()) safeTitle = "Трек";

    QString fullResult = QString("%1 - %2").arg(safeArtist, safeTitle);

    if (fullResult.length() > 60) {
        fullResult = fullResult.left(60).trimmed();
    }
    return fullResult;
}



void FileDownloader::downloadTrack(const QString &url, const QString &trackId, const QString &artist, const QString &title, const QString &imageUrl) {
    if (trackId.isEmpty() || url.isEmpty()) return;

    QString fileName = getSafeFileName(artist, title);
    QString fullPath = downloadDir() + "/" + trackId + ".mp3";
    QString legacyFullPath = downloadDir() + "/" + fileName + ".mp3";

    if (QFile::exists(fullPath)) {
        qDebug() << "[Downloader] File already exists:" << fullPath;
        emit downloadFinished(trackId, fullPath);
        return;
    }

    if (QFile::exists(legacyFullPath)) {
        qDebug() << "[Downloader] Legacy file already exists:" << legacyFullPath;
        emit downloadFinished(trackId, legacyFullPath);
        return;
    }

    if (m_activeDownloads.contains(trackId)) return;
    qDebug() << "--- STARTING REAL DOWNLOAD --- ID:" << trackId << "name:" << fileName;

    QNetworkRequest request((QUrl(url)));
    request.setAttribute(QNetworkRequest::FollowRedirectsAttribute, true);
    request.setHeader(QNetworkRequest::UserAgentHeader, "Mozilla/5.0");
    QSslConfiguration sslConfig = QSslConfiguration::defaultConfiguration();
    sslConfig.setPeerVerifyMode(QSslSocket::VerifyNone);
    request.setSslConfiguration(sslConfig);

    QNetworkReply *reply = m_networkManager->get(request);
    m_activeDownloads.insert(trackId, reply);

    connect(reply, &QNetworkReply::downloadProgress, this, [this, trackId](qint64 bytesReceived, qint64 bytesTotal) {
        if (bytesTotal > 0) {
            int percentage = static_cast<int>((bytesReceived * 100) / bytesTotal);
            emit downloadProgress(trackId, percentage);
        }
    });

    connect(reply, &QNetworkReply::finished, this, [this, reply, trackId, artist, title, imageUrl]() {
        m_activeDownloads.remove(trackId);

        if (reply->error() != QNetworkReply::NoError) {
            qWarning() << "Download error:" << reply->errorString();
            emit downloadError(trackId, reply->errorString());
        } else {
            int statusCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            if (statusCode >= 400) {
                emit downloadError(trackId, "HTTP Error: " + QString::number(statusCode));
            } else {
                QByteArray data = reply->readAll();
                if (data.isEmpty()) {
                    emit downloadError(trackId, "Received empty file");
                } else {
                    saveFile(trackId, artist, title, data);
                    if (!imageUrl.isEmpty()) {
                        downloadCover(trackId, imageUrl, artist, title);
                    }
                }
            }
        }
        reply->deleteLater();
    });
}



void FileDownloader::saveFile(const QString &trackId, const QString &artist, const QString &title, const QByteArray &data) {
    QString fileName = getSafeFileName(artist, title);
    Q_UNUSED(fileName)
    QString baseFilePath = downloadDir() + "/" + trackId;
    QString destPath = baseFilePath + ".mp3";
    QString metaPath = baseFilePath + ".json";

    auto cleanUtf8 = [](QString str) {
        return str.remove(QRegExp("[^a-zA-Zа-яА-Я0-9\\s\\-_\\.\\(\\)]"));
    };

    QJsonObject meta;
    meta["title"] = cleanUtf8(title);
    meta["artist"] = cleanUtf8(artist);
    meta["trackId"] = trackId;
    meta["timestamp"] = QDateTime::currentDateTime().toString(Qt::ISODate);

    QFile metaFile(metaPath);
    if (metaFile.open(QIODevice::WriteOnly)) {
        metaFile.write(QJsonDocument(meta).toJson(QJsonDocument::Indented));
        metaFile.close();
    }

    QFile file(destPath);
    if (file.open(QIODevice::WriteOnly)) {
        file.write(data);
        file.close();
        qDebug() << "--- DOWNLOAD SUCCESS --- Saved to:" << destPath;
        emit downloadFinished(trackId, destPath);
    } else {
        qWarning() << "File Error: Could not write to" << destPath;
        emit downloadError(trackId, "File system error");
    }
}



void FileDownloader::cancelDownload(const QString &trackId) {
    if (m_activeDownloads.contains(trackId)) {
        m_activeDownloads[trackId]->abort();
        m_activeDownloads[trackId]->deleteLater();
        m_activeDownloads.remove(trackId);
        qDebug() << "Download cancelled for:" << trackId;
    }
}



QString FileDownloader::localUrl(const QString &trackId) const {
    QString path = localPath(trackId);
    if (path.isEmpty()) return QString();
    return QUrl::fromLocalFile(path).toString();
}



void FileDownloader::downloadCover(const QString &trackId, const QString &imageUrl, const QString &artist, const QString &title) {
    QNetworkRequest request((QUrl(imageUrl)));

    request.setHeader(QNetworkRequest::UserAgentHeader, "curl/7.88.1");

    QNetworkReply *reply = m_networkManager->get(request);

    QString fileName = getSafeFileName(artist, title);
    Q_UNUSED(fileName)

    QString coverPath = downloadDir() + "/" + trackId + ".jpg";

    connect(reply, &QNetworkReply::finished, this, [this, reply, coverPath, trackId]() {
        if (reply->error() == QNetworkReply::NoError) {
            QFile file(coverPath);
            if (file.open(QIODevice::WriteOnly)) {
                file.write(reply->readAll());
                file.close();
                qDebug() << "Cover saved to:" << coverPath;
                emit coverDownloadFinished(trackId, QUrl::fromLocalFile(coverPath).toString());
            }
        }
        reply->deleteLater();
    });
}



QString FileDownloader::localCoverUrl(const QString &trackId) const {
    QString path = localPath(trackId);
    if (path.isEmpty()) return QString();

    QString coverPath = path.left(path.lastIndexOf('.')) + ".jpg";

    if (QFile::exists(coverPath)) {
        return QUrl::fromLocalFile(coverPath).toString();
    }
    return QString();
}
