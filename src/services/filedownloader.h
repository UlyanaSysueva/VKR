#ifndef FILEDOWNLOADER_H
#define FILEDOWNLOADER_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QFile>
#include <QMap>
#include <QStandardPaths>

class FileDownloader : public QObject {
        Q_OBJECT

    public:
        explicit FileDownloader(QObject *parent = nullptr);

        Q_INVOKABLE bool isDownloaded(const QString &trackId) const;
        Q_INVOKABLE QString localPath(const QString &trackId) const;
        Q_INVOKABLE QString localUrl(const QString &trackId) const;
        Q_INVOKABLE void downloadTrack(const QString &url, const QString &trackId, const QString &artist, const QString &title, const QString &imageUrl, const QString &album = QString());
        Q_INVOKABLE void cancelDownload(const QString &trackId);
        Q_INVOKABLE void saveFile(const QString &trackId, const QString &artist, const QString &title, const QByteArray &data, const QString &album = QString());
        Q_INVOKABLE QString getSafeFileName(const QString &artist, const QString &title) const;
        Q_INVOKABLE QString localCoverUrl(const QString &trackId) const;

    signals:
        void downloadProgress(const QString &trackId, int percent);
        void downloadFinished(const QString &trackId, const QString &path);
        void downloadError(const QString &trackId, const QString &error);
        void coverDownloadFinished(const QString &trackId, const QString &path);

    private:
        QNetworkAccessManager *m_networkManager;
        QMap<QString, QNetworkReply*> m_activeDownloads;

        QString downloadDir() const;
        void downloadCover(const QString &trackId, const QString &imageUrl, const QString &artist, const QString &title);
};

#endif // FILEDOWNLOADER_H
