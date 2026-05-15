#include "database.h"
#include <QDir>
#include <QStandardPaths>
#include <QDebug>

Database::Database(QObject *parent) : QObject(parent), m_initialized(false) {}

Database::~Database() {
    if (m_db.isOpen()) {
    m_db.close();
    }
}

Database& Database::instance() {
    static Database instance;
    return instance;
}

bool Database::initialize() {
        if (m_initialized) {
        return true;
    }

    QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir dir(dataPath);
    if (!dir.exists()) {
        dir.mkpath(".");
    }

    QString dbPath = dataPath + "/musicplayer.db";
    m_db = QSqlDatabase::addDatabase("QSQLITE");
    m_db.setDatabaseName(dbPath);

    if (!m_db.open()) {
        qCritical() << "Database open error:" << m_db.lastError().text();
        return false;
    }

    m_initialized = createTables();
    return m_initialized;
}

bool Database::createTables() {
    QSqlQuery query;

    QString createPlaylistsTable =
        "CREATE TABLE IF NOT EXISTS playlists ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "name TEXT NOT NULL UNIQUE,"
        "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
        ")";

    if (!query.exec(createPlaylistsTable)) {
        qCritical() << "Error creating playlists table:" << query.lastError().text();
        return false;
    }

    QString createPlaylistTracksTable =
        "CREATE TABLE IF NOT EXISTS playlist_tracks ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "playlist_id INTEGER NOT NULL,"
        "track_id TEXT NOT NULL,"
        "title TEXT NOT NULL,"
        "artist TEXT,"
        "album TEXT,"
        "url TEXT,"
        "source TEXT NOT NULL,"
        "position INTEGER,"
        "added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
        "FOREIGN KEY (playlist_id) REFERENCES playlists(id) ON DELETE CASCADE,"
        "UNIQUE(playlist_id, track_id)"
        ")";

    if (!query.exec(createPlaylistTracksTable)) {
        qCritical() << "Error creating playlist_tracks table:" << query.lastError().text();
        return false;
    }

    QString createSavedTracksTable =
        "CREATE TABLE IF NOT EXISTS saved_tracks ("
        "track_id TEXT PRIMARY KEY,"
        "title TEXT NOT NULL,"
        "artist TEXT,"
        "album TEXT,"
        "url TEXT,"
        "source TEXT NOT NULL,"
        "saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
        ")";

    if (!query.exec(createSavedTracksTable)) {
        qCritical() << "Error creating saved_tracks table:" << query.lastError().text();
        return false;
    }

    QString createLyricsTable =
        "CREATE TABLE IF NOT EXISTS lyrics ("
        "track_id TEXT PRIMARY KEY,"
        "text TEXT NOT NULL,"
        "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
        ")";

    if (!query.exec(createLyricsTable)) {
        qCritical() << "Error creating lyrics table:" << query.lastError().text();
        return false;
    }
     return true;
}

QStringList Database::getPlaylistNames() const {
    QStringList names;
    QSqlQuery query("SELECT name FROM playlists ORDER BY id");

    while (query.next()) {
        names << query.value(0).toString();
    }
    return names;
}

QVariantList Database::getPlaylistIds() const {
    QVariantList ids;
    QSqlQuery query("SELECT id FROM playlists ORDER BY id");

    while (query.next()) {
        ids << query.value(0).toInt();
    }
    return ids;
}

int Database::createPlaylist(const QString &name) {
    QSqlQuery query;
    query.prepare("INSERT INTO playlists (name) VALUES (?)");
    query.addBindValue(name);

    if (query.exec()) {
        return query.lastInsertId().toInt();
    }

    qWarning() << "Error creating playlist:" << query.lastError().text();
    return -1;
}

bool Database::deletePlaylist(int playlistId) {
    QSqlQuery query;
    query.prepare("DELETE FROM playlists WHERE id = ?");
    query.addBindValue(playlistId);

    return query.exec();
}

bool Database::renamePlaylist(int playlistId, const QString &newName) {
    QSqlQuery query;
    query.prepare("UPDATE playlists SET name = ? WHERE id = ?");
    query.addBindValue(newName);
    query.addBindValue(playlistId);

    if (!query.exec()) {
        qWarning() << "Error renaming playlist:" << query.lastError().text();
        return false;
    }

    return query.numRowsAffected() >0;
}

bool Database::addTrackToPlaylist(int playlistId,
                                  const QString &trackId,
                                  const QString &title, const QString &artist,
                                  const QString &album, const QString &url,
                                  const QString &source) {
    QSqlQuery query;

    query.prepare("SELECT COALESCE(MAX(position), -1) FROM playlist_tracks WHERE playlist_id = ?");
    query.addBindValue(playlistId);
    int position = -1;
    if (query.exec() && query.next()) {
        position = query.value(0).toInt() +1;
    }

    query.prepare(
        "INSERT OR IGNORE INTO playlist_tracks "
        "(playlist_id, track_id, title, artist, album, url, source, position) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
    query.addBindValue(playlistId);
    query.addBindValue(trackId);
    query.addBindValue(title);
    query.addBindValue(artist);
    query.addBindValue(album);
    query.addBindValue(url);
    query.addBindValue(source);
    query.addBindValue(position);

    bool result = query.exec();
        if (!result) {
        qWarning() << "Error adding track to playlist:" << query.lastError().text();
    }

    return result;
}

bool Database::removeTrackFromPlaylist(int playlistId, int trackRowId) {
    QSqlQuery query;
    query.prepare("DELETE FROM playlist_tracks WHERE id = ? AND playlist_id = ?");
    query.addBindValue(trackRowId);
    query.addBindValue(playlistId);

    return query.exec();
}

QVariantList Database::getPlaylistTracks(int playlistId) const {
 QVariantList tracks;
 QSqlQuery query;
 query.prepare("SELECT id, track_id, title, artist, album, url, source FROM playlist_tracks WHERE playlist_id = ? ORDER BY position");
 query.addBindValue(playlistId);

 if (query.exec()) {
 while (query.next()) {
 QVariantMap track;
 track["rowId"] = query.value(0).toInt();
 track["trackId"] = query.value(1).toString();
 track["title"] = query.value(2).toString();
 track["artist"] = query.value(3).toString();
 track["album"] = query.value(4).toString();
 track["url"] = query.value(5).toString();
 track["source"] = query.value(6).toString();
 tracks << track;
 }
 }

 return tracks;
}

bool Database::isTrackInPlaylist(int playlistId,
                                 const QString &trackId) const {
    QSqlQuery query;

    query.prepare(
        "SELECT COUNT(*) "
        "FROM playlist_tracks "
        "WHERE playlist_id = ? AND track_id = ?");

    query.addBindValue(playlistId);
    query.addBindValue(trackId);

    if (query.exec() && query.next()) {
        return query.value(0).toInt() > 0;
    }

    return false;
}

QVariantList Database::getSavedTracks() const {
    QVariantList tracks;
    QSqlQuery query("SELECT track_id, title, artist, album, url, source FROM saved_tracks ORDER BY saved_at DESC");

    if (query.exec()) {
        while (query.next()) {
            QVariantMap track;
            track["trackId"] = query.value(0).toString();
            track["title"] = query.value(1).toString();
            track["artist"] = query.value(2).toString();
            track["album"] = query.value(3).toString();
            track["url"] = query.value(4).toString();
            track["source"] = query.value(5).toString();
            tracks << track;
        }
    }

    return tracks;
}

bool Database::saveTrack(const QString &trackId,
                         const QString &title,
                         const QString &artist,
                         const QString &album,
                         const QString &url,
                         const QString &source) {
    QSqlQuery query;

    query.prepare(
        "INSERT OR IGNORE INTO saved_tracks "
        "(track_id, title, artist, album, url, source) "
        "VALUES (?, ?, ?, ?, ?, ?)");

    query.addBindValue(trackId);
    query.addBindValue(title);
    query.addBindValue(artist);
    query.addBindValue(album);
    query.addBindValue(url);
    query.addBindValue(source);

    return query.exec();
}

bool Database::removeSavedTrack(const QString &trackId) {
    QSqlQuery query;
    query.prepare("DELETE FROM saved_tracks WHERE track_id = ?");
    query.addBindValue(trackId);

    return query.exec();
}

bool Database::isTrackSaved(const QString &trackId) const {
    QSqlQuery query;
    query.prepare("SELECT COUNT(*) FROM saved_tracks WHERE track_id = ?");
    query.addBindValue(trackId);

    if (query.exec() && query.next()) {
        return query.value(0).toInt() >0;
    }

    return false;
}

bool Database::isTrackSavedByUrl(const QString &url) const {
    if (url.isEmpty()) return false;

    QSqlQuery query;
    query.prepare("SELECT COUNT(*) FROM saved_tracks WHERE url = ?");
    query.addBindValue(url);

    if (query.exec() && query.next()) {
        return query.value(0).toInt() >0;
    }

    return false;
}

bool Database::saveLyrics(const QString &trackId, const QString &text) {
    if (trackId.isEmpty()) return false;

    QSqlQuery query;
    query.prepare("INSERT OR REPLACE INTO lyrics (track_id, text) VALUES (?, ?)");
    query.addBindValue(trackId);
    query.addBindValue(text);

    bool result = query.exec();
    if (!result) {
        qWarning() << "Error saving lyrics:" << query.lastError().text();
    }
    return result;
}

QString Database::getLyrics(const QString &trackId) const {
    if (trackId.isEmpty()) return QString();

    QSqlQuery query;
    query.prepare("SELECT text FROM lyrics WHERE track_id = ?");
    query.addBindValue(trackId);

    if (query.exec() && query.next()) {
        return query.value(0).toString();
    }

    return QString();
}

QString Database::getPlaylistNameById(int id) {
    QSqlQuery q;
    q.prepare("SELECT name FROM playlists WHERE id=?");
    q.addBindValue(id);

    if (q.exec() && q.next())
        return q.value(0).toString();

    return QString("Playlist %1").arg(id);
}


