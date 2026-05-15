#include "playlist.h"

Playlist::Playlist(QObject *parent)
 : QObject(parent)
 , m_id(-1)
{
}

Playlist::Playlist(int id, const QString &name, QObject *parent)
 : QObject(parent)
 , m_id(id)
 , m_name(name)
{
}

QQmlListProperty<Track> Playlist::tracks()
{
 return QQmlListProperty<Track>(this, nullptr,
 &Playlist::appendTrack,
 &Playlist::countTracks,
 &Playlist::atTrack,
 &Playlist::clearTracks);
}

void Playlist::setId(int id)
{
 if (m_id != id) {
 m_id = id;
 emit idChanged();
 }
}

void Playlist::setName(const QString &name)
{
 if (m_name != name) {
 m_name = name;
 emit nameChanged();
 }
}

void Playlist::addTrack(Track *track)
{
 if (track) {
 track->setParent(this);
 m_tracks.append(track);
 emit tracksChanged();
 emit trackCountChanged();
 }
}

void Playlist::removeTrack(int index)
{
 if (index >=0 && index < m_tracks.count()) {
 Track *track = m_tracks.takeAt(index);
 track->deleteLater();
 emit tracksChanged();
 emit trackCountChanged();
 }
}

void Playlist::clear()
{
 qDeleteAll(m_tracks);
 m_tracks.clear();
 emit tracksChanged();
 emit trackCountChanged();
}

void Playlist::appendTrack(QQmlListProperty<Track> *property, Track *track)
{
 Playlist *playlist = qobject_cast<Playlist*>(property->object);
 if (playlist && track) {
 playlist->addTrack(track);
 }
}

int Playlist::countTracks(QQmlListProperty<Track> *property)
{
 Playlist *playlist = qobject_cast<Playlist*>(property->object);
 return playlist ? playlist->m_tracks.count() :0;
}

Track* Playlist::atTrack(QQmlListProperty<Track> *property, int index)
{
 Playlist *playlist = qobject_cast<Playlist*>(property->object);
 return playlist ? playlist->m_tracks.value(index) : nullptr;
}

void Playlist::clearTracks(QQmlListProperty<Track> *property)
{
 Playlist *playlist = qobject_cast<Playlist*>(property->object);
 if (playlist) {
 playlist->clear();
 }
}
