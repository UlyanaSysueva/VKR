#ifndef PLAYER_H
#define PLAYER_H

#include <QObject>
#include <QString>
#include <QMediaPlayer>
#include <QMediaPlaylist>

class Player : public QObject {
    Q_OBJECT

    Q_PROPERTY(QString currentTitle READ currentTitle NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentArtist READ currentArtist NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentAlbum READ currentAlbum NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentCoverUrl READ currentCoverUrl NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentTrackId READ currentTrackId NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentUrl READ currentUrl NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentSource READ currentSource NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentGenre READ currentGenre NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentTags READ currentTags NOTIFY currentTrackChanged)
    Q_PROPERTY(bool isPlaying READ isPlaying NOTIFY playbackStateChanged)
    Q_PROPERTY(QString playbackError READ playbackError NOTIFY playbackErrorChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(qint64 position READ position WRITE seek NOTIFY positionChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(bool shuffle READ shuffle WRITE setShuffle NOTIFY shuffleChanged)
    Q_PROPERTY(bool repeat READ repeat WRITE setRepeat NOTIFY repeatChanged)
    Q_PROPERTY(int currentIndex READ currentIndex NOTIFY currentIndexChanged)
    Q_PROPERTY(int queueCount READ queueCount NOTIFY queueChanged)
    Q_PROPERTY(QVariantList queue READ queue NOTIFY queueChanged)
    Q_PROPERTY(bool hasNext READ hasNext NOTIFY currentIndexChanged)
    Q_PROPERTY(bool hasPrevious READ hasPrevious NOTIFY currentIndexChanged)

    public:
        explicit Player(QObject *parent = nullptr);
        ~Player();

        QString currentTitle() const { return m_currentTitle; }
        QString currentArtist() const { return m_currentArtist; }
        QString currentAlbum() const { return m_currentAlbum; }
        QString currentCoverUrl() const { return m_currentCoverUrl; }
        QString currentTrackId() const { return m_currentTrackId; }
        QString currentUrl() const { return m_currentUrl; }
        QString currentSource() const { return m_currentSource; }
        QString currentGenre() const { return m_currentGenre; }
        QString currentTags() const { return m_currentTags; }
        QString playbackError() const { return m_playbackError; }
        bool isPlaying() const;
        qint64 duration() const;
        qint64 position() const;
        int volume() const;
        bool shuffle() const { return m_shuffle; }
        bool repeat() const { return m_repeat; }

    public slots:
        void play();
        void pause();
        void playTrack(const QString &url, const QString &title = QString(),
        const QString &artist = QString(), const QString &album = QString(),
        const QString &coverUrl = QString());
        void setQueue(const QVariantList &tracks);
        void playTrackAt(int index);
        Q_INVOKABLE int findTrackIndex(const QString &trackId) const;
        Q_INVOKABLE void removeFromQueue(const QString &trackId);
        void playNext();
        void playPrevious();
        void seek(qint64 position);
        void setVolume(int volume);
        void setShuffle(bool shuffle);
        void setRepeat(bool repeat);
        void shuffleQueue();

    public:
        int currentIndex() const { return m_currentIndex; }
        int queueCount() const { return m_queue.count(); }
        QVariantList queue() const { return m_queue; }
        bool hasNext() const { return m_currentIndex >=0 && m_currentIndex < m_queue.count() -1; }
        bool hasPrevious() const { return m_currentIndex >0; }

    signals:
        void currentTrackChanged();
        void playbackStateChanged();
        void playbackErrorChanged();
        void durationChanged();
        void positionChanged();
        void volumeChanged();
        void shuffleChanged();
        void repeatChanged();
        void trackFinished();
        void currentIndexChanged();
        void queueChanged();
        void queueCountChanged();
        void hasNextChanged();
        void hasPreviousChanged();

    private slots:
        void onMediaStatusChanged(QMediaPlayer::MediaStatus status);
        void onPositionChanged(qint64 position);
        void onDurationChanged(qint64 duration);
        void onStateChanged(QMediaPlayer::State state);
        void onError(QMediaPlayer::Error error);

    private:
        QMediaPlayer *m_mediaPlayer;
        QString m_currentTitle;
        QString m_currentArtist;
        QString m_currentAlbum;
        QString m_currentCoverUrl;
        QString m_currentTrackId;
        QString m_currentUrl;
        QString m_currentSource;
        QString m_currentGenre;
        QString m_currentTags;
        bool m_shuffle;
        bool m_repeat;
        QString m_playbackError;
        QVariantList m_queue;
        int m_currentIndex;
        QVariantList m_originalQueue;
};

#endif // PLAYER_H
