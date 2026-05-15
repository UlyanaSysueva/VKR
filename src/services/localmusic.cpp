#include "localmusic.h"

#include <QDir>

#include <QFileInfo>

#include <QStandardPaths>

#include <QDebug>

#include <QUrl>

#include <QMediaPlayer>

#include <QMediaMetaData>

#include <QEventLoop>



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



if (fileName.contains(" - ")) {

QStringList parts = fileName.split(" - ");

artist = parts.at(0).trimmed();

title = parts.at(1).trimmed();

} else {

artist = tr("Неизвестный исполнитель");

title = fileName;

}



track["trackId"] = info.absoluteFilePath();

track["title"] = title;

track["artist"] = artist;

track["album"] = info.dir().dirName();

track["url"] = QUrl::fromLocalFile(filePath).toString();

track["coverUrl"] = "";

track["duration"] = 0;

track["source"] = "local";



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
