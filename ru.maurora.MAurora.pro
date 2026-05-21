TARGET = ru.maurora.MAurora

TEMPLATE = app

CONFIG += auroraapp c++11

QT += qml quick sql multimedia network gui

SOURCES += src/main.cpp \
 src/database/database.cpp \
 src/viewmodels/player.cpp \
 src/viewmodels/playlistmanager.cpp \
 src/viewmodels/recommendationmanager.cpp \
 src/services/localmusic.cpp \
 src/services/jamendoapi.cpp \
 src/services/filedownloader.cpp

HEADERS += src/database/database.h \
 src/services/logger.h \
 src/viewmodels/player.h \
 src/viewmodels/playlistmanager.h \
 src/viewmodels/recommendationmanager.h \
 src/services/localmusic.h \
 src/services/jamendoapi.h \
 src/services/filedownloader.h

DISTFILES += rpm/ru.maurora.MAurora.spec \
 qml/pages/CategoryTracksPage.qml \
 qml/pages/HomeTab.qml \
 qml/pages/JamendoFilterPage.qml \
 qml/pages/JamendoSimilarPage.qml \
 qml/pages/PlayerPage.qml \
 ru.maurora.MAurora.desktop \
 qml/MAurora.qml \
 qml/cover/DefaultCoverPage.qml \
 qml/components/BottomPlayerBar.qml \
 qml/components/PlayerControls.qml \
 qml/components/PlaylistPickerDialog.qml \
 qml/components/TrackDelegate.qml \
 qml/components/TrackInfoDialog.qml \
 qml/pages/AboutPage.qml \
 qml/pages/LibraryPage.qml \
 qml/pages/LocalMusicPage.qml \
 qml/pages/JamendoPage.qml \
 qml/pages/MainPage.qml \
 qml/pages/PlaylistPage.qml \
 qml/pages/PlaylistsPage.qml \
 qml/pages/RecommendationsPage.qml \
 qml/pages/LyricsPage.qml \
 qml/pages/SavedTracksPage.qml

icons86.files = icons/86x86/ru.maurora.MAurora.png
icons86.path = /usr/share/icons/hicolor/86x86/apps

icons108.files = icons/108x108/ru.maurora.MAurora.png
icons108.path = /usr/share/icons/hicolor/108x108/apps

icons128.files = icons/128x128/ru.maurora.MAurora.png
icons128.path = /usr/share/icons/hicolor/128x128/apps

icons172.files = icons/172x172/ru.maurora.MAurora.png
icons172.path = /usr/share/icons/hicolor/172x172/apps

INSTALLS += icons86 icons108 icons128 icons172

CONFIG += auroraapp_i18n

TRANSLATIONS += translations/ru.maurora.MAurora.ts translations/ru.maurora.MAurora-ru.ts
