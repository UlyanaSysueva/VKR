#ifndef TRACK_H
#define TRACK_H

#include <QObject>
#include <QVariantMap>
#include <QString>
#include <QUrl>

class Track : public QObject
{
 Q_OBJECT
 Q_PROPERTY(QString trackId READ trackId WRITE setTrackId NOTIFY trackIdChanged)
 Q_PROPERTY(QString title READ title WRITE setTitle NOTIFY titleChanged)
 Q_PROPERTY(QString artist READ artist WRITE setArtist NOTIFY artistChanged)
 Q_PROPERTY(QString album READ album WRITE setAlbum NOTIFY albumChanged)
 Q_PROPERTY(QUrl url READ url WRITE setUrl NOTIFY urlChanged)
 Q_PROPERTY(QString source READ source WRITE setSource NOTIFY sourceChanged)
 Q_PROPERTY(int duration READ duration WRITE setDuration NOTIFY durationChanged)
 Q_PROPERTY(QString coverUrl READ coverUrl WRITE setCoverUrl NOTIFY coverUrlChanged)

public:
 explicit Track(QObject *parent = nullptr);
 Track(const QString &trackId, const QString &title, const QString &artist,
 const QString &album, const QUrl &url, const QString &source,
 int duration =0, const QString &coverUrl = QString(),
 QObject *parent = nullptr);

 QString trackId() const { return m_trackId; }
 QString title() const { return m_title; }
 QString artist() const { return m_artist; }
 QString album() const { return m_album; }
 QUrl url() const { return m_url; }
 QString source() const { return m_source; }
 int duration() const { return m_duration; }
 QString coverUrl() const { return m_coverUrl; }

 void setTrackId(const QString &trackId);
 void setTitle(const QString &title);
 void setArtist(const QString &artist);
 void setAlbum(const QString &album);
 void setUrl(const QUrl &url);
 void setSource(const QString &source);
 void setDuration(int duration);
 void setCoverUrl(const QString &coverUrl);

 Q_INVOKABLE QVariantMap toMap() const;
 static Track* fromMap(const QVariantMap &map, QObject *parent = nullptr);

signals:
 void trackIdChanged();
 void titleChanged();
 void artistChanged();
 void albumChanged();
 void urlChanged();
 void sourceChanged();
 void durationChanged();
 void coverUrlChanged();

private:
 QString m_trackId;
 QString m_title;
 QString m_artist;
 QString m_album;
 QUrl m_url;
 QString m_source;
 int m_duration;
 QString m_coverUrl;
};

#endif // TRACK_H
