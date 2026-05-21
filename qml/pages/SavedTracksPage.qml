import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: savedTracksPage
    allowedOrientations: Orientation.All

    // Ссылка на глобальную тему
    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_surface: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_divider: isDark ? "#2E231D" : "#E8D8CA"

    // Синхронизация системных цветов Silica (убираем синеву)
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_surface : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // Основной фон страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Ручной диммер для контекстного меню
    Rectangle {
        id: manualDimmer
        anchors.fill: parent
        color: "#000000"
        opacity: listView.contextMenuOpen ? (isDark ? 0.6 : 0.3) : 0.0
        visible: opacity > 0
        z: 5
        Behavior on opacity { FadeAnimation {} }
    }

    // Мягкое атмосферное свечение сверху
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
        // Индикатор для диммера
        property bool contextMenuOpen: contextMenu !== null

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        clip: true
        spacing: 12
        model: savedTracksModel

        header: Item {
            width: listView.width; height: 180
            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 8

                Label {
                    text: qsTr("Сохранённые")
                    font.pixelSize: 42
                    font.bold: true
                    color: c_textPrimary
                }
                Label {
                    text: savedTracksModel.count > 0 ? qsTr("Сбереженных мелодий: %1").arg(savedTracksModel.count) : qsTr("Хранилище пусто")
                    font.pixelSize: 18
                    color: c_accent
                }
            }
        }

        delegate: TrackDelegate {
            // Убираем стандартную синюю вспышку Silica
            highlightedColor: "transparent"

            track: {
                "trackId": model.trackId,
                "title": model.title,
                "artist": model.artist,
                "album": model.album || "",
                "url": model.url,
                "coverUrl": model.coverUrl || "",
                "duration": model.duration || 0,
                "source": model.source || "saved"
            }

            isPlaying: currentTrackId === model.trackId && player.isPlaying

            onPlayClicked: {
                if (player.currentTrackId === model.trackId && player.isPlaying) {
                    player.pause()
                } else {
                    var queue = []
                    for (var i = 0; i < savedTracksModel.count; i++) {
                        var item = savedTracksModel.get(i)
                        queue.push({
                            "trackId": item.trackId,
                            "title": item.title,
                            "artist": item.artist,
                            "url": item.url,
                            "coverUrl": item.coverUrl || ""
                        })
                    }
                    player.setQueue(queue)
                    player.playTrackAt(index)
                }
            }

            onAddToPlaylistClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            onInfoClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            onLyricsClicked: pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            onRecommendationsClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })

            onDeleteClicked: {
                playlistManager.removeSavedTrack(model.trackId)
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    ListModel { id: savedTracksModel }

    function reloadSavedTracks() {
        var tracks = playlistManager.getSavedTracks()
        savedTracksModel.clear()
        for (var i = 0; i < tracks.length; i++) {
            var t = tracks[i];
            savedTracksModel.append({
                "trackId": t.trackId || "",
                "title": t.title || "Unknown",
                "artist": t.artist || "Unknown",
                "album": t.album || "",
                "url": t.url || "",
                "coverUrl": t.coverUrl || "",
                "duration": t.duration || 0,
                "source": t.source || "saved"
            })
        }
    }

    Component.onCompleted: reloadSavedTracks()

    onStatusChanged: {
        if (status === PageStatus.Active) {
            reloadSavedTracks()
        }
    }

    Connections {
        target: playlistManager
        onSavedTracksChanged: reloadSavedTracks()
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
