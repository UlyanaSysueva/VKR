import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: savedTracksPage
    allowedOrientations: Orientation.All

    // --- СИНХРОНИЗАЦИЯ ПАЛИТРЫ (как в LocalMusicPage) ---
    palette {
        highlightDimmerColor: Qt.rgba(0, 0, 0, 0.6)
        highlightColor: Qt.rgba(165/255, 106/255, 58/255, 0.15) // Медный c_accent с прозрачностью
        highlightBackgroundColor: "#1A1411" // Наш c_surface
    }

    // --- ПАЛИТРА (Концепт "Медный матовый") ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#8E7A6D"
    readonly property color c_divider: "#2E231D"

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: savedTracksPage.c_bgTop }
            GradientStop { position: 1.0; color: savedTracksPage.c_bgBottom }
        }
    }

    // Ручной диммер для контекстного меню
    Rectangle {
        id: manualDimmer
        anchors.fill: parent
        color: "#000000"
        opacity: listView.contextMenuOpen ? 0.6 : 0.0
        visible: opacity > 0
        z: 5
        Behavior on opacity { FadeAnimation {} }
    }

    // Мягкое свечение сверху
    Rectangle {
        width: parent.width * 1.2; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top; anchors.topMargin: -width * 0.45
        radius: width / 2; color: c_accent; opacity: 0.08; smooth: true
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
                anchors.fill: parent; anchors.margins: 24; anchors.topMargin: 54; spacing: 8
                Label {
                    text: qsTr("Ваша кузница")
                    font.pixelSize: 42; font.bold: true; color: savedTracksPage.c_textPrimary
                }
                Label {
                    text: savedTracksModel.count > 0 ? qsTr("Сбереженных мелодий: %1").arg(savedTracksModel.count) : qsTr("Хранилище пусто")
                    font.pixelSize: 18; color: savedTracksPage.c_accent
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

    // ... остальная логика (ListModel, Connections, BottomPlayerBar) без изменений
    ListModel { id: savedTracksModel }

    function reloadSavedTracks() {
        var tracks = playlistManager.getSavedTracks()
        savedTracksModel.clear()
        for (var i = 0; i < tracks.length; i++) savedTracksModel.append(tracks[i])
    }

    Component.onCompleted: reloadSavedTracks()

    onStatusChanged: {
        if (status === PageStatus.Active) reloadSavedTracks()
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
