#include "track.h"

Track::Track(QObject *parent)
 : QObject(parent)
 , m_duration(0)
{
}

Track::Track(const QString &trackId, const QString &title, const QString &artist,
 const QString &album, const QUrl &url, const QString &source,
 int duration, const QString &coverUrl, QObject *parent)
 : QObject(parent)
 , m_trackId(trackId)
 , m_title(title)
 , m_artist(artist)
 , m_album(album)
 , m_url(url)
 , m_source(source)
 , m_duration(duration)
 , m_coverUrl(coverUrl)
{
}

void Track::setTrackId(const QString &trackId)
{
 if (m_trackId != trackId) {
 m_trackId = trackId;
 emit trackIdChanged();
 }
}

void Track::setTitle(const QString &title)
{
 if (m_title != title) {
 m_title = title;
 emit titleChanged();
 }
}

void Track::setArtist(const QString &artist)
{
 if (m_artist != artist) {
 m_artist = artist;
 emit artistChanged();
 }
}

void Track::setAlbum(const QString &album)
{
 if (m_album != album) {
 m_album = album;
 emit albumChanged();
 }
}

void Track::setUrl(const QUrl &url)
{
 if (m_url != url) {
 m_url = url;
 emit urlChanged();
 }
}

void Track::setSource(const QString &source)
{
 if (m_source != source) {
 m_source = source;
 emit sourceChanged();
 }
}

void Track::setDuration(int duration)
{
 if (m_duration != duration) {
 m_duration = duration;
 emit durationChanged();
 }
}

void Track::setCoverUrl(const QString &coverUrl)
{
 if (m_coverUrl != coverUrl) {
 m_coverUrl = coverUrl;
 emit coverUrlChanged();
 }
}

QVariantMap Track::toMap() const
{
 QVariantMap map;
 map["trackId"] = m_trackId;
 map["title"] = m_title;
 map["artist"] = m_artist;
 map["album"] = m_album;
 map["url"] = m_url.toString();
 map["source"] = m_source;
 map["duration"] = m_duration;
 map["coverUrl"] = m_coverUrl;
 return map;
}

Track* Track::fromMap(const QVariantMap &map, QObject *parent)
{
 Track *track = new Track(parent);
 track->setTrackId(map["trackId"].toString());
 track->setTitle(map["title"].toString());
 track->setArtist(map["artist"].toString());
 track->setAlbum(map["album"].toString());
 track->setUrl(QUrl(map["url"].toString()));
 track->setSource(map["source"].toString());
 track->setDuration(map["duration"].toInt());
 track->setCoverUrl(map["coverUrl"].toString());
 return track;
}
