#include "player.h"
#include <QDebug>
#include <QDateTime>
#include <QTime>
#include <QNetworkRequest>
#include <QMediaContent>
#include <QSslConfiguration>
#include <QSslSocket>
#include <QTimer>
#include <QStandardPaths>
#include <QFile>

Player::Player(QObject *parent) : QObject(parent),
        m_mediaPlayer(new QMediaPlayer(this)),
        m_shuffle(false),
        m_repeat(false),
        m_playbackError(QString()),
        m_currentIndex(-1) {

    qsrand(QTime::currentTime().msec());

    connect(m_mediaPlayer, &QMediaPlayer::mediaStatusChanged, this, &Player::onMediaStatusChanged);
    connect(m_mediaPlayer, &QMediaPlayer::positionChanged, this, &Player::onPositionChanged);
    connect(m_mediaPlayer, &QMediaPlayer::durationChanged, this, &Player::onDurationChanged);
    connect(m_mediaPlayer, &QMediaPlayer::stateChanged, this, &Player::onStateChanged);
    connect(m_mediaPlayer, static_cast<void(QMediaPlayer::*)(QMediaPlayer::Error)>(&QMediaPlayer::error), this, &Player::onError);

    m_mediaPlayer->setVolume(50);
}


Player::~Player() { }


bool Player::isPlaying() const { return m_mediaPlayer->state() == QMediaPlayer::PlayingState; }


qint64 Player::duration() const { return m_mediaPlayer->duration(); }


qint64 Player::position() const {
    return m_mediaPlayer->position();
}

int Player::volume() const {
    return m_mediaPlayer->volume();
}

void Player::play(){
    m_mediaPlayer->play();
}

void Player::pause(){
    m_mediaPlayer->pause();
}

void Player::playTrack(const QString &url,
                       const QString &title,
                       const QString &artist,
                       const QString &album,
                       const QString &coverUrl) {
    m_playbackError.clear();

    emit playbackErrorChanged();

    m_currentTitle = title;
    m_currentArtist = artist;
    m_currentAlbum = album;
    m_currentCoverUrl = coverUrl;
    m_currentGenre = "";
    m_currentTags = "";
    m_currentTrackId = "";
    m_currentUrl = url;
    m_currentSource = "";

    emit currentTrackChanged();

    qDebug() << "Playing URL:" << url;

    m_mediaPlayer->stop();
    m_playbackError.clear();

    emit playbackErrorChanged();

    QUrl mediaUrl = QUrl::fromUserInput(url);

    qDebug() << "Attempting to play:" << mediaUrl.toString();

    m_mediaPlayer->setMedia(QMediaContent(mediaUrl));
    QTimer::singleShot(200, m_mediaPlayer, &QMediaPlayer::play);
}



void Player::setQueue(const QVariantList &tracks) {
    m_originalQueue = tracks;
    m_queue = tracks;

    QString currentId;

    if (m_currentIndex >=0 && m_currentIndex < m_queue.count()) {
        currentId = m_queue.at(m_currentIndex).toMap().value("trackId").toString();
    }

    if (m_shuffle && m_queue.count() > 1) shuffleQueue();
    if (!currentId.isEmpty()) m_currentIndex = findTrackIndex(currentId);

    emit queueChanged();
    emit queueCountChanged();
    emit currentIndexChanged();
    emit hasNextChanged();
    emit hasPreviousChanged();
}



void Player::playTrackAt(int index) {
    if (index < 0 || index >= m_queue.count()) return;

    m_currentIndex = index;
    QVariantMap track = m_queue.at(index).toMap();

    m_currentTitle = track.value("title").toString();
    m_currentArtist = track.value("artist").toString();

    if (m_currentArtist.isEmpty()) {
        m_currentArtist = track.value("author").toString();
    }

    if (m_currentArtist.isEmpty()) {
        m_currentArtist = tr("Неизвестный исполнитель");
    }

    m_currentAlbum = track.value("album").toString();
    m_currentCoverUrl = track.value("coverUrl").toString();
    m_currentTrackId = track.value("trackId").toString();
    m_currentGenre = track.value("genre").toString();
    m_currentTags = track.value("all_tags").toString();
    m_currentUrl = track.value("url").toString();
    m_currentSource = track.value("source").toString();

    emit currentTrackChanged();
    emit currentIndexChanged();
    emit hasNextChanged();
    emit hasPreviousChanged();

    m_mediaPlayer->stop();

    QUrl mediaUrl;
    QString savedPath = QStandardPaths::writableLocation(QStandardPaths::MusicLocation) + "/MAurora/" + m_currentTrackId + ".mp3";

    if (QFile::exists(savedPath)) {
        qDebug() << "--- PLAYING SAVED FILE ---" << savedPath;
        mediaUrl = QUrl::fromLocalFile(savedPath);
    }

    else if (m_currentUrl.contains("jamendo.com")) {
        qDebug() << "--- STREAMING ACTIVE ---" << m_currentUrl;
        mediaUrl = QUrl::fromUserInput(m_currentUrl);
    } else mediaUrl = QUrl::fromUserInput(m_currentUrl);

    m_mediaPlayer->setMedia(QMediaContent(mediaUrl));
    QTimer::singleShot(500, m_mediaPlayer, &QMediaPlayer::play);
}







int Player::findTrackIndex(const QString &trackId) const {
    if (trackId.isEmpty()) return -1;

    for (int i =0; i < m_queue.count(); i++) {
        QVariantMap track = m_queue.at(i).toMap();
        if (track.value("trackId").toString() == trackId) return i;
    }
    return -1;
}



void Player::removeFromQueue(const QString &trackId) {
    if (trackId.isEmpty()) return;

    int index = findTrackIndex(trackId);
    if (index < 0) return;

    qDebug() << "Removing from queue:" << trackId << "at index:" << index;

    m_queue.removeAt(index);

    if (index < m_currentIndex) {
        m_currentIndex--;
    } else if (index == m_currentIndex && m_currentIndex >= m_queue.count()) {
        m_currentIndex = qMax(0, m_queue.count() - 1);
        playTrackAt(m_currentIndex);
    }

    emit queueChanged();
    emit queueCountChanged();
    emit currentIndexChanged();
    emit hasNextChanged();
    emit hasPreviousChanged();
}



void Player::playNext() {
    if (m_repeat) {
        qDebug() << "Repeat is ON: restarting current track instead of next";
        seek(0);
        play();
        return;
    }

    if (!hasNext()) return;
    playTrackAt(m_currentIndex + 1);
}



void Player::playPrevious() {
    if (m_repeat) {
        qDebug() << "Repeat is ON: restarting current track instead of previous";
        seek(0);
        play();
        return;
    }

    if (!hasPrevious()) return;
    playTrackAt(m_currentIndex - 1);
}


void Player::seek(qint64 position) {
    m_mediaPlayer->setPosition(position);
}


void Player::setVolume(int volume) {
    m_mediaPlayer->setVolume(volume);
    emit volumeChanged();
}


void Player::setShuffle(bool shuffle) {
    if (m_shuffle == shuffle) return;

    m_shuffle = shuffle;
    emit shuffleChanged();

    if (m_shuffle) {
        shuffleQueue();
    } else {
        QString currentId;
    if (m_currentIndex >= 0 && m_currentIndex < m_queue.count()) {
        currentId = m_queue.at(m_currentIndex).toMap().value("trackId").toString();
    }

    m_queue = m_originalQueue;

    if (!currentId.isEmpty()) {
        m_currentIndex = findTrackIndex(currentId);
    }

    emit queueChanged();
    emit currentIndexChanged();
    }
}



void Player::setRepeat(bool repeat){
    if (m_repeat != repeat) {
        m_repeat = repeat;
        emit repeatChanged();
    }
}



void Player::shuffleQueue() {
    if (m_queue.count() <=1) return;

    QVariant currentTrack;

    if (m_currentIndex >=0 && m_currentIndex < m_queue.count()) {
        currentTrack = m_queue.at(m_currentIndex);
    }

    for (int i = m_queue.count() -1; i >0; i--) {
        int j = qrand() % (i +1);
        m_queue.swap(i, j);
    }

    if (!currentTrack.isNull()) {
        int newIndex = -1;

        for(int i=0; i < m_queue.count(); ++i) {
            if(m_queue.at(i).toMap()["trackId"] == currentTrack.toMap()["trackId"]) {
                newIndex = i;
                break;
            }
        }

        if (newIndex != -1) {
            m_queue.swap(0, newIndex);
            m_currentIndex = 0;
        }
    }

    emit queueChanged();
    emit currentIndexChanged();
}



void Player::onMediaStatusChanged(QMediaPlayer::MediaStatus status) {
    if (status == QMediaPlayer::EndOfMedia) {
        if (m_repeat) {
            m_mediaPlayer->play();
        }
        else if (hasNext()) playNext();

        else if (m_queue.count() > 0) {
            qDebug() << "Playlist ended, looping to start";
            playTrackAt(0);
        }
        else {
            emit trackFinished();
        }
    }
}


void Player::onPositionChanged(qint64 /*position*/) { emit positionChanged(); }


void Player::onDurationChanged(qint64 /*duration*/) { emit durationChanged(); }


void Player::onStateChanged(QMediaPlayer::State /*state*/) { emit playbackStateChanged(); }


void Player::onError(QMediaPlayer::Error error) {
    m_playbackError = m_mediaPlayer->errorString();
    qWarning() << "Media player error:" << error << m_playbackError;
    emit playbackErrorChanged();
}
