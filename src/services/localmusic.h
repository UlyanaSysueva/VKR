#ifndef LOCALMUSIC_H
#define LOCALMUSIC_H

#include <QObject>
#include <QVariantList>
#include <QStringList>

class LocalMusic : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool scanning READ scanning NOTIFY scanningChanged)
    Q_PROPERTY(int tracksFound READ tracksFound NOTIFY tracksFoundChanged)

    public:
        explicit LocalMusic(QObject *parent = nullptr);

        bool scanning() const { return m_scanning; }
        int tracksFound() const { return m_tracksFound; }

        Q_INVOKABLE void scanMusicFolders();
        Q_INVOKABLE void scanCustomFolder(const QString &path);
        Q_INVOKABLE QVariantList getLocalTracks() const;
        Q_INVOKABLE QStringList getMusicFolders() const;
        Q_INVOKABLE void addMusicFolder(const QString &path);
        Q_INVOKABLE void removeMusicFolder(const QString &path);
        Q_INVOKABLE bool deleteLocalTrack(const QString &filePath);
        Q_INVOKABLE QVariantList getFilteredTracks(const QString &search) const;
        Q_INVOKABLE QVariantList getGroupedData(const QString &mode, const QString &search) const;
        Q_INVOKABLE QVariantList getTracksForCategory(const QString &categoryType, const QString &categoryName) const;


    signals:
        void scanningChanged();
        void tracksFoundChanged();
        void scanStarted();
        void scanFinished(const QVariantList &tracks);
        void scanError(const QString &error);

    private:
        bool m_scanning;
        int m_tracksFound;
        QStringList m_musicFolders;
        QVariantList m_localTracks;


        void scanDirectory(const QString &path);
        bool isAudioFile(const QString &fileName) const;
        QVariantMap extractMetadata(const QString &filePath);
};

#endif // LOCALMUSIC_H
