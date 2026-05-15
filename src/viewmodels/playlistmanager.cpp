#include "playlistmanager.h"
#include <QDebug>

PlaylistManager::PlaylistManager(QObject *parent) : QObject(parent),
    m_database(Database::instance()),
    m_currentPlaylistId(-1) {}


QStringList PlaylistManager::playlistNames() const { return m_database.getPlaylistNames(); }

QVariantList PlaylistManager::playlistIds() const { return m_database.getPlaylistIds(); }

QVariantList PlaylistManager::currentPlaylistTracks() const { return m_currentPlaylistTracks; }

void PlaylistManager::setCurrentPlaylistId(int id) {
    if (m_currentPlaylistId != id) {
        m_currentPlaylistId = id;
        loadPlaylist(id);
        emit currentPlaylistIdChanged();
    }
}



bool PlaylistManager::createPlaylist(const QString &name) {
    if (name.trimmed().isEmpty()) {
        qWarning() << "Playlist name cannot be empty";
        return false;
    }

    int playlistId = m_database.createPlaylist(name.trimmed());
    if (playlistId >0) {
        emit playlistNamesChanged();
        emit playlistCreated(playlistId, name.trimmed());
        return true;
    }
    return false;
}



bool PlaylistManager::deletePlaylist(int playlistId) {
    if (m_database.deletePlaylist(playlistId)) {
        if (m_currentPlaylistId == playlistId) {
            m_currentPlaylistId = -1;
            m_currentPlaylistName.clear();
            m_currentPlaylistTracks.clear();
            emit currentPlaylistIdChanged();
            emit currentPlaylistNameChanged();
            emit currentPlaylistTracksChanged();
        }

        emit playlistNamesChanged();
        emit playlistDeleted(playlistId);
        return true;
    }
    return false;
}



bool PlaylistManager::renamePlaylist(int playlistId, const QString &newName) {
    if (newName.trimmed().isEmpty()) {
        qWarning() << "Playlist name cannot be empty";
        return false;
    }
    if (m_database.renamePlaylist(playlistId, newName.trimmed())) {
        emit playlistNamesChanged();
        if (m_currentPlaylistId == playlistId) {
            m_currentPlaylistName = newName.trimmed();
            emit currentPlaylistNameChanged();
        }
        return true;
    }
    return false;
}

bool PlaylistManager::addTrackToPlaylist(int playlistId, const QVariantMap &track) {
    return m_database.addTrackToPlaylist(
                playlistId,
                track["trackId"].toString(),
                track["title"].toString(),
                track["artist"].toString(),
                track["album"].toString(),
                track["url"].toString(),
                track["source"].toString()
    );
}

bool PlaylistManager::removeTrackFromPlaylist(int playlistId, int trackRowId) {
    bool result = m_database.removeTrackFromPlaylist(playlistId, trackRowId);
    if (result && m_currentPlaylistId == playlistId) {
        loadPlaylist(playlistId);
    }
    return result;
}



void PlaylistManager::loadPlaylist(int playlistId) {
    m_currentPlaylistId = playlistId;

    if (playlistId == -1) {
        m_currentPlaylistName.clear();
        m_currentPlaylistTracks.clear();
    } else {
        m_currentPlaylistName = m_database.getPlaylistNameById(playlistId);
        m_currentPlaylistTracks = m_database.getPlaylistTracks(playlistId);
    }
    emit currentPlaylistNameChanged();
    emit currentPlaylistTracksChanged();
}

void PlaylistManager::refreshPlaylists() { emit playlistNamesChanged(); }

QVariantList PlaylistManager::getSavedTracks() const { return m_database.getSavedTracks(); }

bool PlaylistManager::saveTrack(const QVariantMap &track) {
    QString trackId = track["trackId"].toString();

    if (m_database.isTrackSaved(trackId)) {
        emit trackSavedChanged(trackId, true);
        return true;
    }

    bool result = m_database.saveTrack(
                trackId,
                track["title"].toString(),
                track["artist"].toString(),
                track["album"].toString(),
                track["url"].toString(),
                track["source"].toString()
    );

    if (result) {
        emit savedTracksChanged();
        emit trackSavedChanged(trackId, true);
    }
    return result;
}

bool PlaylistManager::removeSavedTrack(const QString &trackId) {
    bool result = m_database.removeSavedTrack(trackId);

    if (result) {
        emit savedTracksChanged();
        emit trackSavedChanged(trackId, false);
    }
    return result;
}

bool PlaylistManager::isTrackInPlaylist(int playlistId, const QString &trackId) const {
    return m_database.isTrackInPlaylist(playlistId, trackId);
}

bool PlaylistManager::isTrackSaved(const QString &trackId) const {
    return m_database.isTrackSaved(trackId);
}

bool PlaylistManager::isTrackSavedByUrl(const QString &url) const {
    return m_database.isTrackSavedByUrl(url);
}

bool PlaylistManager::saveLyrics(const QString &trackId, const QString &text) {
    return m_database.saveLyrics(trackId, text);
}

QString PlaylistManager::getLyrics(const QString &trackId) const {
    return m_database.getLyrics(trackId);
}
