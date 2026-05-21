#include "recommendationmanager.h"
#include <QDebug>
#include "../services/jamendoapi.h"

RecommendationManager::RecommendationManager(QObject *parent) : QObject(parent) {}

QVariantList RecommendationManager::getRecommendations(const QVariantMap &currentTrack, const QVariantList &, int) {
    Q_UNUSED(currentTrack)
    return QVariantList();
}

void RecommendationManager::handleTracksReceived(const QVariantList &tracks) {
    emit netRecommendationsReady(tracks);
}

int RecommendationManager::calculateScore(const QVariantMap &t1, const QVariantMap &t2){

    int score =0;

    QString a1 = t1.value("artist").toString().trimmed().toLower();
    QString a2 = t2.value("artist").toString().trimmed().toLower();

    if (!a1.isEmpty() && a1 == a2) score += 50;

    if (!t1.value("genre").toString().isEmpty() &&
            t1.value("genre") == t2.value("genre")) score += 30;

    if (!t1.value("album").toString().isEmpty() &&
            t1.value("album") == t2.value("album")) score += 20;

    if (score == 0) score = 1;

    return score;
}



void RecommendationManager::fetchRemoteRecommendations(const QString &genre, const QString &tags, const QString &trackId){
    if (!m_api) return;

    // ВАЖНО: убедитесь, что API сбрасывает внутренний список перед новым запросом
    // если в JamendoApi есть метод очистки, вызовите его здесь
    disconnect(m_api, &JamendoApi::tracksReceived, this, &RecommendationManager::handleTracksReceived);
    connect(m_api, &JamendoApi::tracksReceived, this, &RecommendationManager::handleTracksReceived, Qt::UniqueConnection);

    if (!trackId.isEmpty()) {
        m_api->getSimilarTracks(trackId, 20);
    } else {
        m_api->fetchSmartRecommendations(genre, tags);
    }
}
