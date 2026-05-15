#include <auroraapp.h>
#include <QtQuick>
#include <QQmlContext>
#include <QDebug>
#include <QTime>
#include <QNetworkProxyFactory>
#include <QSslConfiguration>
#include <QSslSocket>

#include "database/database.h"
#include "viewmodels/player.h"
#include "viewmodels/recommendationmanager.h"
#include "services/localmusic.h"
#include "services/jamendoapi.h"
#include "services/filedownloader.h"
#include "viewmodels/playlistmanager.h"

int main(int argc, char *argv[]) {
    qDebug() << "=== MAIN START ===";

    qputenv("QT_SSL_USE_TEMPORARY_KEY_FILE", "1");
    qputenv("QT_AUDIO_ROLE", "music");
    QNetworkProxyFactory::setUseSystemConfiguration(false);
    QScopedPointer<QGuiApplication> app(Aurora::Application::application(argc, argv));
    qsrand(static_cast<uint>(QTime::currentTime().msec()));
    app->setOrganizationName(QStringLiteral("ru.maurora"));
    app->setApplicationName(QStringLiteral("MAurora"));

    qDebug() << "App created";

    QSslConfiguration sslConf = QSslConfiguration::defaultConfiguration();
    sslConf.setPeerVerifyMode(QSslSocket::VerifyNone);
    QSslConfiguration::setDefaultConfiguration(sslConf);

    if (!Database::instance().initialize()) {
        qWarning() << "Failed to initialize database";
    } else {
        qDebug() << "Database initialized";
    }

    Player *player = new Player();
    LocalMusic *localMusic = new LocalMusic();
    JamendoApi *jamendoApi = new JamendoApi();
    PlaylistManager *playlistManager = new PlaylistManager();
    FileDownloader *fileDownloader = new FileDownloader();
    RecommendationManager *recommendationManager = new RecommendationManager();
    qDebug() << "ViewModels created";

    recommendationManager ->setApi(jamendoApi);

    QObject::connect(jamendoApi, &JamendoApi::tracksReceived,
                     recommendationManager, &RecommendationManager::netRecommendationsReady);

    QObject::connect(jamendoApi, &JamendoApi::errorOccurred, [recommendationManager](const QString &err){
        qWarning() << "RecManager received API error:" << err;
        emit recommendationManager->netRecommendationsReady(QVariantList());
    });

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    QQmlContext *context = view->rootContext();

    context->setContextProperty("player", player);
    context->setContextProperty("localMusic", localMusic);
    context->setContextProperty("jamendoApi", jamendoApi);
    context->setContextProperty("playlistManager", playlistManager);
    context->setContextProperty("fileDownloader", fileDownloader);
    context->setContextProperty("recommendationManager", recommendationManager);
    qDebug() << "ViewModels exposed to QML";

    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/MAurora.qml")));

    qDebug() << "QML loaded";

    view->show();

    qDebug() << "View shown";

    return app->exec();
}
