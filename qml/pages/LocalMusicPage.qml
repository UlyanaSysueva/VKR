import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: localMusicPage
    allowedOrientations: Orientation.All

    // Ссылка на глобальную тему
    property bool isDark: appWindow.isDark

    /* ==========
       ПАЛИТРА (Убираем синий акцент Silica)
       ==========
    */
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? "#2A1E18" : "#F0F0F0"
        primaryColor: c_textPrimary
    }

    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // 1. Динамический градиентный фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // 2. Декоративное мягкое свечение вверху
    Rectangle {
        width: parent.width * 1.2; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        radius: width / 2
        color: c_accent
        opacity: isDark ? 0.08 : 0.12
        smooth: true
    }

    SilicaListView {
        id: listView
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        model: localTracksModel
        clip: true
        spacing: 12

        header: Item {
            width: listView.width
            height: 160

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.top: parent.top
                anchors.topMargin: 54
                spacing: 8

                Label {
                    text: qsTr("Локальные файлы")
                    font.pixelSize: 42
                    font.bold: true
                    color: c_textPrimary
                }
                Label {
                    text: localTracksModel.count > 0
                          ? qsTr("Треков в коллекции: %1").arg(localTracksModel.count)
                          : qsTr("Поиск музыки...")
                    font.pixelSize: 18
                    color: c_accent
                }
            }
        }

        ViewPlaceholder {
            enabled: localTracksModel.count === 0 && !localMusic.scanning
            text: qsTr("Локальные треки не найдены")
            hintText: qsTr("Сканирование папок с музыкой...")
            // Используем Silica-стиль для текста подсказки
        }

        delegate: TrackDelegate {
            id: trackDelegate
            track: {
                "trackId": model.trackId,
                "title": model.title,
                "artist": model.artist,
                "album": model.album,
                "url": model.url,
                "coverUrl": model.coverUrl || "",
                "duration": model.duration || 0,
                "source": model.source || "local"
            }

            isPlaying: currentTrackId === model.trackId && player.isPlaying

            // Добавляем обработку клика по самому делегату (чтобы плеер вызывался сразу)
            onClicked: {
                playThisTrack()
            }

            onPlayClicked: {
                if (player.currentTitle === model.title && player.isPlaying) {
                    player.pause()
                } else {
                    playThisTrack()
                }
            }

            // Вынес логику запуска в отдельную функцию, чтобы не дублировать
            function playThisTrack() {
                var queue = []
                var targetTrackId = model.trackId
                for (var i = 0; i < localTracksModel.count; i++) {
                    var item = localTracksModel.get(i)
                    queue.push({
                        "trackId": item.trackId,
                        "title": item.title,
                        "artist": item.artist,
                        "album": item.album,
                        "url": item.url,
                        "coverUrl": item.coverUrl || "",
                        "duration": item.duration || 0,
                        "source": item.source || "local"
                    })
                }
                player.setQueue(queue)

                if (player.shuffle) {
                    var idx = player.findTrackIndex(targetTrackId)
                    if (idx >= 0) {
                        player.playTrackAt(idx)
                        return
                    }
                }
                player.playTrackAt(index)
            }

            onAddToPlaylistClicked: {
                pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            }

            onInfoClicked: {
                pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            }

            onDeleteClicked: {
                if (localMusic.deleteLocalTrack(track.trackId)) {
                    for (var i = 0; i < localTracksModel.count; i++) {
                        if (localTracksModel.get(i).trackId === track.trackId) {
                            localTracksModel.remove(i)
                            break
                        }
                    }
                }
            }

            onLyricsClicked: {
                pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            }

            onRecommendationsClicked: {
                pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    ListModel {
        id: localTracksModel
    }

    Connections {
        target: localMusic
        onScanFinished: {
            localTracksModel.clear()
            for (var i = 0; i < tracks.length; i++) {
                localTracksModel.append(tracks[i])
            }
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: localMusic.scanning
        visible: running
        size: BusyIndicatorSize.Large
        color: c_accent
    }

    Component.onCompleted: {
        localMusic.scanMusicFolders()
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
