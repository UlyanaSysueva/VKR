#ifndef JAMENDOAPI_H
#define JAMENDOAPI_H

#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QNetworkAccessManager>
#include <QHash>

class QNetworkReply;

class JamendoApi : public QObject {
    Q_OBJECT

    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)

    public:
        explicit JamendoApi(QObject *parent = nullptr);
        ~JamendoApi();

        bool loading() const { return m_loading; }

        Q_INVOKABLE void getPopularTracks(int page =0, int limit =10);
        Q_INVOKABLE void getNewTracks(int page =0, int limit =10);
        Q_INVOKABLE void getTracks(int page =0, int limit =10);
        Q_INVOKABLE void getTracksOffset(int offset =0, int limit =10);
        Q_INVOKABLE void searchTracks(const QString &query, int page =0, int limit =10);
        Q_INVOKABLE void searchTracksOffset(const QString &query, int offset =0, int limit =10);
        Q_INVOKABLE void reset();
        Q_INVOKABLE void fetchSmartRecommendations(const QString &genre, const QString &tags);
        Q_INVOKABLE void getTracksByGenre(const QString &genreTag, int offset = 0, int limit = 30);
        Q_INVOKABLE void getTracksByCountry(const QString &countryCode, int offset = 0, int limit = 30);
        Q_INVOKABLE void getTracksByFilter(const QString &filterType, const QString &filterValue, int offset = 0, int limit = 30);
        Q_INVOKABLE void getTracksCombined(const QString &tag, const QString &country, int offset, int limit);
        Q_INVOKABLE void getSimilarTracks(const QString &trackId, int limit);

    signals:
        void loadingChanged();
        void tracksReceived(const QVariantList &tracks);
        void errorOccurred(const QString &error);


    private:
        void makeRequest(const QString &url);
        void setLoading(bool loading);
        QVariantList parseTracks(const QByteArray &data);

    private:
        bool m_loading;
        int m_requestCounter;
        QNetworkAccessManager *m_networkManager;
        QNetworkReply *m_currentReply;
        QTimer *m_searchTimer;
        QTimer *m_timeoutTimer;
        QString m_pendingQuery;
        QHash<QString, QVariantList> m_cache;
};

#endif // JAMENDOAPI_H
