#include "localmusic.h"
#include <QDir>
#include <QFileInfo>
#include <QStandardPaths>
#include <QDebug>
#include <QUrl>
#include <QMediaPlayer>
#include <QMediaMetaData>
#include <QEventLoop>
#include <QJsonDocument>
#include <QJsonObject>

LocalMusic::LocalMusic(QObject *parent) : QObject(parent), m_scanning(false), m_tracksFound(0) {
    m_musicFolders << QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    m_musicFolders << "/run/media/1000/Music";
    m_musicFolders << "/home/default/Music";
}

void LocalMusic::scanMusicFolders() {
    if (m_scanning) return;

    m_scanning = true;
    m_localTracks.clear();
    emit scanningChanged();
    emit scanStarted();

    for (const QString &folder : m_musicFolders) {
        if (QDir(folder).exists()) scanDirectory(folder);
    }

    m_tracksFound = m_localTracks.count();
    m_scanning = false;
    emit tracksFoundChanged();
    emit scanningChanged();
    emit scanFinished(m_localTracks);
}

void LocalMusic::scanCustomFolder(const QString &path) {
    if (m_scanning) return;

    QDir dir(path);
    if (!dir.exists()) {
        emit scanError("Directory does not exist: " + path);
        return;
    }

    m_scanning = true;
    m_localTracks.clear();
    emit scanningChanged();
    emit scanStarted();

    scanDirectory(path);
    m_tracksFound = m_localTracks.count();
    m_scanning = false;
    emit tracksFoundChanged();
    emit scanningChanged();
    emit scanFinished(m_localTracks);
}

void LocalMusic::scanDirectory(const QString &path) {
    QDir dir(path);
    QFileInfoList files = dir.entryInfoList(QDir::Files | QDir::Readable, QDir::Name);

    for (const QFileInfo &file : files) {
        if (isAudioFile(file.fileName())) {
            QVariantMap track = extractMetadata(file.absoluteFilePath());
            if (!track.isEmpty()) {
                m_localTracks << QVariant::fromValue(track);
            }
        }
    }

    QFileInfoList subdirs = dir.entryInfoList(QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    for (const QFileInfo &subdir : subdirs) {
        scanDirectory(subdir.absoluteFilePath());
    }
}

bool LocalMusic::isAudioFile(const QString &fileName) const {
    static const QStringList audioExtensions = {
        ".mp3", ".flac", ".aac", ".ogg", ".wav", ".wma",
        ".m4a", ".opus"
    };

    for (const QString &ext : audioExtensions) {
        if (fileName.endsWith(ext, Qt::CaseInsensitive)) {
            return true;
        }
    }
    return false;
}

QVariantMap LocalMusic::extractMetadata(const QString &filePath) {
    QVariantMap track;
    QFileInfo info(filePath);

    if (!info.exists()) return track;

    QString fileName = info.baseName();
    QString artist;
    QString title;
    QString album = ""; // Будет определено ниже

    if (fileName.contains(" - ")) {
        QStringList parts = fileName.split(" - ");
        artist = parts.at(0).trimmed();
        title = parts.at(1).trimmed();
    } else {
        artist = tr("Неизвестный исполнитель");
        title = fileName;
    }

    // Базовые параметры
    track["trackId"] = info.absoluteFilePath();
    track["title"] = title;
    track["artist"] = artist;
    track["url"] = QUrl::fromLocalFile(filePath).toString();
    track["duration"] = 0;
    track["source"] = "local";

    QString coverPath = info.absolutePath() + "/" + fileName + ".jpg";
    bool jsonFound = false;

    // Сначала ищем JSON-файл метаданных, ассоциированный напрямую по имени трека
    QString jsonPath = info.absolutePath() + "/" + info.baseName() + ".json";
    QFile directJson(jsonPath);

    if (directJson.exists() && directJson.open(QIODevice::ReadOnly)) {
        QJsonDocument doc = QJsonDocument::fromJson(directJson.readAll());
        directJson.close();
        if (doc.isObject()) {
            QJsonObject obj = doc.object();
            if (obj.contains("album") && !obj.value("album").toString().isEmpty()) {
                album = obj.value("album").toString().trimmed();
                jsonFound = true;
            }
        }
    }

    // Если прямой JSON не найден, ищем подходящий JSON по совпадению внутреннего поля "fileName"
    if (!jsonFound) {
        QDir dir(info.absolutePath());
        QStringList jsonFiles = dir.entryList(QStringList() << "*.json", QDir::Files);
        for (const QString &jsonName : jsonFiles) {
            QFile f(info.absolutePath() + "/" + jsonName);
            if (f.open(QIODevice::ReadOnly)) {
                QJsonDocument doc = QJsonDocument::fromJson(f.readAll());
                f.close();
                if (doc.isObject()) {
                    QJsonObject obj = doc.object();
                    if (obj.value("fileName").toString() == info.fileName()) {
                        // Нашли метаданные! Вытаскиваем альбом и переназначаем обложку
                        if (obj.contains("album") && !obj.value("album").toString().isEmpty()) {
                            album = obj.value("album").toString().trimmed();
                        }
                        QFileInfo jsonInfo(f);
                        coverPath = jsonInfo.absolutePath() + "/" + jsonInfo.completeBaseName() + ".jpg";
                        jsonFound = true;
                        break;
                    }
                }
            }
        }
    }

    // Если из JSON метаданные альбома получить не удалось, используем имя папки
    if (album.isEmpty()) {
        album = info.dir().dirName();
        if (album.isEmpty() || album == "Music" || album == "local") {
            album = tr("Неизвестный альбом");
        }
    }
    track["album"] = album;

    // Проверка физического наличия файла обложки на диске
    if (QFile::exists(coverPath)) {
        track["coverUrl"] = QUrl::fromLocalFile(coverPath).toString();
    } else {
        track["coverUrl"] = "";
    }

    return track;
}

QVariantList LocalMusic::getLocalTracks() const { return m_localTracks; }

QStringList LocalMusic::getMusicFolders() const { return m_musicFolders; }

void LocalMusic::addMusicFolder(const QString &path) {
    if (!m_musicFolders.contains(path)) {
        m_musicFolders << path;
    }
}

void LocalMusic::removeMusicFolder(const QString &path) { m_musicFolders.removeAll(path); }

bool LocalMusic::deleteLocalTrack(const QString &filePath) {
    if (filePath.isEmpty()) return false;
    QFile file(filePath);
    if (!file.exists()) return false;

    bool removed = file.remove();
    if (removed) {
        for (int i =0; i < m_localTracks.count(); i++) {
            QVariantMap track = m_localTracks.at(i).toMap();
            if (track.value("url").toString() == QUrl::fromLocalFile(filePath).toString() ||
            track.value("trackId").toString() == filePath) {
                m_localTracks.removeAt(i);
                break;
            }
        }
        m_tracksFound = m_localTracks.count();
        emit tracksFoundChanged();
    }
    return removed;
}

QVariantList LocalMusic::getFilteredTracks(const QString &search) const {
    if (search.isEmpty()) return m_localTracks;

    QVariantList filtered;
    QString s = search.toLower();

    for (const QVariant &v : m_localTracks) {
        QVariantMap track = v.toMap();
        if (track["title"].toString().toLower().contains(s) ||
            track["artist"].toString().toLower().contains(s)) {
            filtered << v;
        }
    }
    return filtered;
}

QVariantList LocalMusic::getGroupedData(const QString &mode, const QString &search) const {
    QMap<QString, int> groups;
    const QString keyField = (mode == "artists") ? "artist" : "album";
    const QString s = search.trimmed().toLower();

    for (const QVariant &v : m_localTracks) {
        const QVariantMap track = v.toMap();
        const QString key = track.value(keyField).toString().trimmed();

        // Пропускаем пустые и неизвестные, если это не соответствует поиску
        if (key.isEmpty() || key.compare("Unknown", Qt::CaseInsensitive) == 0 || key.compare(tr("Неизвестный исполнитель"), Qt::CaseInsensitive) == 0) {
            continue;
        }

        if (s.isEmpty() || key.toLower().contains(s)) {
            groups[key]++;
        }
    }

    QVariantList result;
    for (auto it = groups.constBegin(); it != groups.constEnd(); ++it) {
        QVariantMap group;
        group["groupName"] = it.key();
        group["trackCount"] = it.value();
        result << group;
    }
    return result;
}

// Новый метод для быстрой и точной фильтрации на стороне C++
QVariantList LocalMusic::getTracksForCategory(const QString &categoryType, const QString &categoryName) const {
    QVariantList filtered;
    const QString keyField = (categoryType == "artist") ? "artist" : "album";

    for (const QVariant &v : m_localTracks) {
        QVariantMap track = v.toMap();
        if (track.value(keyField).toString() == categoryName) {
            filtered << v;
        }
    }
    return filtered;
}
