import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: localMusicPage
    allowedOrientations: Orientation.All

    palette {
        highlightDimmerColor: Qt.rgba(0, 0, 0, 0.6)
        highlightColor: Qt.rgba(165/255, 106/255, 58/255, 0.15) // Наш медный (c_accent) с прозрачностью
        highlightBackgroundColor: "#1A1411" // Наш c_surface
    }

    // --- ТЁМНАЯ КОФЕЙНАЯ ПАЛИТРА ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#120D0A"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F5E9DE"
    readonly property color c_textSecondary: "#BDAA99"

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // Глубокий градиентный фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: localMusicPage.c_bgTop }
            GradientStop { position: 1.0; color: localMusicPage.c_bgBottom }
        }
    }
    Rectangle {
        id: manualDimmer
        anchors.fill: parent
        color: "#000000"
        // Проявляется только когда на странице открыто любое контекстное меню
        opacity: listView.contextMenuOpen ? 0.6 : 0.0
        visible: opacity > 0
        z: 5 // Выше списка, но ниже самого меню
        Behavior on opacity { FadeAnimation {} }
    }

    // Мягкое свечение сверху для атмосферы
    Rectangle {
        width: parent.width * 1.2; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        radius: width / 2
        color: c_accent
        opacity: 0.08
        smooth: true
    }

    SilicaListView {
        id: listView
        property bool contextMenuOpen: contextMenu !== null
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        model: localTracksModel
        clip: true
        spacing: 12 // Немного отступа между элементами

        // Кастомный заголовок в новом стиле
        header: Item {
            width: listView.width
            height: 140
            Column {
                anchors.left: parent.left
                anchors.margins: 24
                anchors.top: parent.top
                anchors.topMargin: 54
                spacing: 8
                Label {
                    text: qsTr("Локальные файлы")
                    font.pixelSize: 38
                    font.bold: true
                    color: c_textPrimary
                }
                Label {
                    text: localTracksModel.count > 0 ? qsTr("Треков: %1").arg(localTracksModel.count) : qsTr("Библиотека пуста")
                    font.pixelSize: 16
                    color: c_accent
                }
            }
        }

        ViewPlaceholder {
            enabled: localTracksModel.count === 0 && !localMusic.scanning
            text: qsTr("Локальные треки не найдены")
            hintText: qsTr("Сканирование папок с музыкой...")
        }

        delegate: TrackDelegate {
            // Передача данных (твоя рабочая структура)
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

            onPlayClicked: {
                if (player.currentTitle === model.title && player.isPlaying) {
                    player.pause()
                } else {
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
            }

            onAddToPlaylistClicked: {
                pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            }

            onInfoClicked: {
                pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            }

            onDeleteClicked: {
                console.log("[Local] delete:", track.trackId)
                var removed = localMusic.deleteLocalTrack(track.trackId)
                if (removed) {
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

        VerticalScrollDecorator {}
    }

    ListModel { id: localTracksModel }

    Connections {
        target: localMusic
        onScanFinished: {
            console.log("Scan finished, tracks count:", tracks.length)
            localTracksModel.clear()
            for (var i = 0; i < tracks.length; i++) {
                localTracksModel.append(tracks[i])
            }
            logTrackCovers()
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: localMusic.scanning
        visible: running
        size: BusyIndicatorSize.Large
    }

    Component.onCompleted: {
        localMusic.scanMusicFolders()
    }

    function logTrackCovers() {
        for (var i = 0; i < localTracksModel.count; i++) {
            var t = localTracksModel.get(i)
            console.log("Track", i, "coverUrl:", t.coverUrl || "EMPTY")
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10 // Гарантируем, что бар поверх списка
    }
}
