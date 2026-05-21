import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: similarPage
    allowedOrientations: Orientation.All

    property string trackId: ""
    property string trackTitle: ""
    property bool loading: true

    // Цвета из appWindow
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property bool isDark: appWindow.isDark

    // Убираем синеву Silica
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_cardTop : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    // Фоновый градиент
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        anchors.bottomMargin: bottomBar.height
        clip: true
        model: similarModel
        spacing: 12

        header: Item {
            width: listView.width
            height: 160
            Column {
                anchors.left: parent.left; anchors.leftMargin: 24
                anchors.top: parent.top; anchors.topMargin: 24
                spacing: 6
                Label { text: qsTr("Похожие треки"); font.pixelSize: 42; font.bold: true; color: c_textPrimary }
                Label { text: qsTr("На основе: ") + trackTitle; font.pixelSize: 18; color: c_accent; width: listView.width - 48; elide: Text.ElideRight }
            }
        }

        delegate: TrackDelegate {
            id: trackItem
            width: listView.width

            showDownloadButton: true

            track: ({
                "trackId": model.trackId || "",
                "title": model.title || "Unknown",
                "artist": model.artist || "Unknown",
                "album": model.album || "",
                "url": model.url || "",
                "coverUrl": model.coverUrl || "",
                "duration": model.duration || 0,
                "source": "jamendo"
            })

            isPlaying: player.currentTrackId === track.trackId && player.isPlaying

            // Обработчики сигналов, которые определены в вашем TrackDelegate.qml
            onClicked: playFromPage(index)
            onPlayClicked: player.currentTrackId === track.trackId && player.isPlaying ? player.pause() : playFromPage(index)
            onDownloadClicked: fileDownloader.downloadTrack(track.url, track.trackId, track.artist, track.title, track.coverUrl)

            // Обработчики меню из TrackDelegate.qml
            onInfoClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            onRecommendationsClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            onAddToPlaylistClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
        }

        VerticalScrollDecorator { color: c_accent }
    }

    // Индикатор загрузки
    BusyIndicator {
        anchors.centerIn: parent
        running: similarPage.loading
        size: BusyIndicatorSize.Large
        palette.highlightColor: c_accent
    }

    // Нижняя панель плеера
    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        width: parent.width
        z: 10
    }

    ListModel { id: similarModel }

    function playFromPage(idx) {
        var queue = []
        for (var i = 0; i < similarModel.count; i++) {
            var item = similarModel.get(i)
            queue.push({
                "trackId": item.trackId, "title": item.title, "artist": item.artist,
                "album": item.album, "url": item.url, "coverUrl": item.coverUrl,
                "duration": item.duration, "source": "jamendo"
            })
        }
        player.setQueue(queue)
        player.playTrackAt(idx)
    }

    Connections {
        target: recommendationManager
        onNetRecommendationsReady: {
            similarModel.clear()
            var shuffled = tracks.sort(function(){ return 0.5 - Math.random() });
            for (var i = 0; i < Math.min(shuffled.length, 20); i++) {
                similarModel.append(shuffled[i])
            }
            similarPage.loading = false
        }
    }

    Component.onCompleted: recommendationManager.fetchRemoteRecommendations("", "", trackId)
}
