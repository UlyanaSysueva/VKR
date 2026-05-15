#ifndef PLAYLISTMANAGER_H
#define PLAYLISTMANAGER_H

#include <QObject>
#include <QStringList>
#include <QVariantList>
#include "../database/database.h"

class PlaylistManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList playlistNames READ playlistNames NOTIFY playlistNamesChanged)
    Q_PROPERTY(QVariantList playlistIds READ playlistIds NOTIFY playlistNamesChanged)
    Q_PROPERTY(int currentPlaylistId READ currentPlaylistId WRITE setCurrentPlaylistId NOTIFY currentPlaylistIdChanged)
    Q_PROPERTY(QString currentPlaylistName READ currentPlaylistName NOTIFY currentPlaylistNameChanged)
    Q_PROPERTY(QVariantList currentPlaylistTracks READ currentPlaylistTracks NOTIFY currentPlaylistTracksChanged)

    public:
        explicit PlaylistManager(QObject *parent = nullptr);

        QStringList playlistNames() const;
        QVariantList playlistIds() const;
        int currentPlaylistId() const { return m_currentPlaylistId; }
        QString currentPlaylistName() const { return m_currentPlaylistName; }
        QVariantList currentPlaylistTracks() const;

        void setCurrentPlaylistId(int id);

        Q_INVOKABLE bool createPlaylist(const QString &name);
        Q_INVOKABLE bool deletePlaylist(int playlistId);
        Q_INVOKABLE bool renamePlaylist(int playlistId, const QString &newName);
        Q_INVOKABLE bool addTrackToPlaylist(int playlistId, const QVariantMap &track);
        Q_INVOKABLE bool removeTrackFromPlaylist(int playlistId, int trackRowId);
        Q_INVOKABLE void loadPlaylist(int playlistId);
        Q_INVOKABLE void refreshPlaylists();
        Q_INVOKABLE QVariantList getSavedTracks() const;
        Q_INVOKABLE bool saveTrack(const QVariantMap &track);
        Q_INVOKABLE bool removeSavedTrack(const QString &trackId);
        Q_INVOKABLE bool isTrackSaved(const QString &trackId) const;
        Q_INVOKABLE bool isTrackSavedByUrl(const QString &url) const;
        Q_INVOKABLE bool isTrackInPlaylist(int playlistId, const QString &trackId) const;
        Q_INVOKABLE bool saveLyrics(const QString &trackId, const QString &text);
        Q_INVOKABLE QString getLyrics(const QString &trackId) const;

    signals:
        void playlistNamesChanged();
        void currentPlaylistIdChanged();
        void currentPlaylistNameChanged();
        void currentPlaylistTracksChanged();
        void playlistCreated(int playlistId, const QString &name);
        void playlistDeleted(int playlistId);
        void savedTracksChanged();
        void trackSavedChanged(const QString &trackId, bool saved);

    private:
        Database &m_database;
        int m_currentPlaylistId;
        QString m_currentPlaylistName;
        QVariantList m_currentPlaylistTracks;
};

#endif // PLAYLISTMANAGER_H
