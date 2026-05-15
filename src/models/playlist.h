#ifndef PLAYLIST_H
#define PLAYLIST_H

#include <QObject>
#include <QString>
#include <QQmlListProperty>
#include "track.h"

class Playlist : public QObject
{
 Q_OBJECT
 Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
 Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
 Q_PROPERTY(int trackCount READ trackCount NOTIFY trackCountChanged)
 Q_PROPERTY(QQmlListProperty<Track> tracks READ tracks NOTIFY tracksChanged)

public:
 explicit Playlist(QObject *parent = nullptr);
 Playlist(int id, const QString &name, QObject *parent = nullptr);

 int id() const { return m_id; }
 QString name() const { return m_name; }
 int trackCount() const { return m_tracks.count(); }
 QQmlListProperty<Track> tracks();

 void setId(int id);
 void setName(const QString &name);

 Q_INVOKABLE void addTrack(Track *track);
 Q_INVOKABLE void removeTrack(int index);
 Q_INVOKABLE void clear();

signals:
 void idChanged();
 void nameChanged();
 void trackCountChanged();
 void tracksChanged();

private:
 static void appendTrack(QQmlListProperty<Track> *property, Track *track);
 static int countTracks(QQmlListProperty<Track> *property);
 static Track *atTrack(QQmlListProperty<Track> *property, int index);
 static void clearTracks(QQmlListProperty<Track> *property);

 int m_id;
 QString m_name;
 QList<Track*> m_tracks;
};

#endif // PLAYLIST_H
