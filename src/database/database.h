#ifndef DATABASE_H
#define DATABASE_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QStringList>
#include <QVariantList>

class Database : public QObject {
    Q_OBJECT
    Q_DISABLE_COPY(Database)

    public:
        static Database& instance();

        Q_INVOKABLE bool initialize();

        Q_INVOKABLE QStringList getPlaylistNames() const;
        Q_INVOKABLE QVariantList getPlaylistIds() const;

        Q_INVOKABLE int createPlaylist(const QString &name);
        Q_INVOKABLE bool deletePlaylist(int playlistId);
        Q_INVOKABLE bool renamePlaylist(int playlistId, const QString &newName);
        Q_INVOKABLE bool isTrackInPlaylist(int playlistId, const QString &trackId) const;

        Q_INVOKABLE bool addTrackToPlaylist(
                int playlistId,
                const QString &trackId,
                const QString &title,
                const QString &artist,
                const QString &album,
                const QString &url,
                const QString &source);

        Q_INVOKABLE bool removeTrackFromPlaylist(int playlistId, int trackRowId);

        Q_INVOKABLE QVariantList getPlaylistTracks(int playlistId) const;
        Q_INVOKABLE QVariantList getSavedTracks() const;

        Q_INVOKABLE bool saveTrack(
                const QString &trackId,
                const QString &title,
                const QString &artist,
                const QString &album,
                const QString &url,
                const QString &source);

        Q_INVOKABLE bool removeSavedTrack(const QString &trackId);
        Q_INVOKABLE bool isTrackSaved(const QString &trackId) const;
        Q_INVOKABLE bool isTrackSavedByUrl(const QString &url) const;

        Q_INVOKABLE bool saveLyrics(const QString &trackId, const QString &text);
        Q_INVOKABLE QString getLyrics(const QString &trackId) const;

        QString getPlaylistNameById(int id);

    private:
        explicit Database(QObject *parent = nullptr);
        ~Database();

        QSqlDatabase m_db;
        bool m_initialized;

        bool createTables();
};

#endif // DATABASE_H
