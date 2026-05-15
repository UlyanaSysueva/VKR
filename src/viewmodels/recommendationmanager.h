#ifndef RECOMMENDATIONMANAGER_H
#define RECOMMENDATIONMANAGER_H

#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QNetworkAccessManager>
#include <QNetworkReply>

class JamendoApi;

class RecommendationManager : public QObject {
    Q_OBJECT

    public:
        explicit RecommendationManager(QObject *parent = nullptr);
        void setApi(JamendoApi* api) { m_api = api; }
        Q_INVOKABLE QVariantList getRecommendations(const QVariantMap &currentTrack, const QVariantList &allTracks, int limit =5);

    private:
        int calculateScore(const QVariantMap &t1, const QVariantMap &t2);
        JamendoApi* m_api = nullptr;

    signals:
        void netRecommendationsReady(const QVariantList &netTracks);

    public slots:
        void fetchRemoteRecommendations(const QString &genre, const QString &tags);
};

#endif // RECOMMENDATIONMANAGER_H
