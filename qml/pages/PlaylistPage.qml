import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: playlistPage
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

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: playlistPage.c_bgTop }
            GradientStop { position: 1.0; color: playlistPage.c_bgBottom }
        }
    }

    // Ручной диммер для контекстного меню (копируем логику из LocalMusicPage)
    Rectangle {
        id: manualDimmer
        anchors.fill: parent
        color: "#000000"
        opacity: listView.contextMenuOpen ? 0.6 : 0.0
        visible: opacity > 0
        z: 5
        Behavior on opacity { FadeAnimation {} }
    }

    // Атмосферное свечение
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
        // Проверка открытия меню для диммера
        property bool contextMenuOpen: contextMenu !== null

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        clip: true
        spacing: 12
        model: playlistManager.currentPlaylistTracks

        header: Item {
            width: listView.width
            height: 180
            Column {
                anchors.fill: parent
                anchors.margins: 24
                anchors.topMargin: 54
                spacing: 8
                Label {
                    text: playlistManager.currentPlaylistName || qsTr("Сплав мелодий")
                    font.pixelSize: 42
                    font.bold: true
                    color: playlistPage.c_textPrimary
                    elide: Text.ElideRight
                    width: parent.width
                }
                Label {
                    text: qsTr("В этой подборке: %1 треков").arg(listView.count)
                    font.pixelSize: 18
                    color: playlistPage.c_accent
                }
            }
        }

        delegate: TrackDelegate {
            // Теперь эти свойства будут подхватывать обновленную palette страницы
            highlightedColor: "transparent"

            track: {
                "trackId": modelData.trackId,
                "title": modelData.title,
                "artist": modelData.artist,
                "album": modelData.album || "",
                "url": modelData.url,
                "coverUrl": modelData.coverUrl || "",
                "duration": modelData.duration || 0,
                "source": "playlist"
            }

            isPlaying: currentTrackId === modelData.trackId && player.isPlaying

            onPlayClicked: {
                if (player.currentTrackId === modelData.trackId && player.isPlaying) {
                    player.pause()
                } else {
                    var queue = []
                    for (var i = 0; i < playlistManager.currentPlaylistTracks.length; i++) {
                        var t = playlistManager.currentPlaylistTracks[i]
                        queue.push({
                            "trackId": t.trackId,
                            "title": t.title,
                            "artist": t.artist,
                            "url": t.url,
                            "coverUrl": t.coverUrl || ""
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
                if (modelData.rowId > 0) {
                    playlistManager.removeTrackFromPlaylist(playlistManager.currentPlaylistId, modelData.rowId)
                }
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
