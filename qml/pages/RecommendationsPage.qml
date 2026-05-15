import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: recommendationsPage
    allowedOrientations: Orientation.All

    property var currentTrack: null
    property var sourceTracks: []
    property string sourceTitle: ""
    property string currentTrackId: player ? (player.currentTrackId || "") : ""

    SilicaListView {
        id: listView
        anchors.fill: parent
        anchors.bottomMargin: bottomBar.visible ? bottomBar.height : 0

        header: Column {
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: "Рекомендации"
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: Theme.paddingLarge
                anchors.right: parent.right
                anchors.rightMargin: Theme.paddingLarge
                text: currentTrack
                ? "Похоже на: " + (currentTrack.artist || "?") + " — " + (currentTrack.title || "?")
                : "Воспроизведите трек, чтобы получить рекомендации"
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }

            SectionHeader {
                text: "Похожие треки"
                visible: recommendationsModel.count > 0
                }
        }

        model: recommendationsModel

        ViewPlaceholder {
            enabled: recommendationsModel.count === 0 && !busyIndicator.running
            text: "Нет рекомендаций"
            hintText: "Воспроизведите трек или выберите из плейлиста"
        }

        delegate: TrackDelegate {
            width: ListView.view.width
            showDuration: false
            showDownloadButton: true

            track: ({
                "trackId": model.trackId || "",
                "title": model.title || "Без названия",
                "artist": model.artist || "Неизвестен",
                "album": model.album || "",
                "url": model.url || "",
                "coverUrl": model.coverUrl || "",
                "duration": model.duration || 0,
                "source": model.source || "jamendo"
            })

            isPlaying: player.currentTrackId === track.trackId && player.isPlaying

            onPlayClicked: {
                if (!track.url) return

                var cleanQueue = []

                for (var i = 0; i < recommendationsModel.count; i++) {
                    var item = recommendationsModel.get(i)
                    cleanQueue.push({
                        "trackId": item.trackId || "",
                        "title": item.title || "",
                        "artist": item.artist || "",
                        "album": item.album || "",
                        "url": item.url || "",
                        "coverUrl": item.coverUrl || "",
                        "duration": item.duration || 0,
                        "source": item.source || "jamendo"
                    })
                }

                console.log("[RecPage] Setting queue, size:", cleanQueue.length)
                player.setQueue(cleanQueue)
                player.playTrackAt(index)
            }



            onLyricsClicked: {
                pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            }

            onDownloadClicked: {
                fileDownloader.downloadTrack(track.url, track.trackId, track.artist, track.title, track.coverUrl)
            }
        }
        VerticalScrollDecorator {}
    }

    ListModel { id: recommendationsModel }

    BusyIndicator {
        id: busyIndicator
        anchors.centerIn: parent
        running: false
    }

    onCurrentTrackChanged: {
        if (currentTrack && currentTrack.trackId) {
            reloadRecommendations()
        }
    }

    function reloadRecommendations() {
        if (busyIndicator.running || !currentTrack) return
        debounceTimer.restart()
    }

    function performActualReload() {
        if (recommendationsPage.status !== PageStatus.Active || !currentTrack) return
        recommendationsModel.clear()
        busyIndicator.running = true

        var targetGenre = currentTrack.genre || ""
        var targetTags = player.currentTags || ""

        console.log("[RecPage] Sending delayed request for Genre:", targetGenre)

        recommendationManager.fetchRemoteRecommendations(
            targetGenre,
            targetTags
        )
    }

    Connections {
        target: recommendationManager
        onNetRecommendationsReady: {
            console.log("[RecPage] Received netTracks, count:", netTracks.length)
            for (var i = 0; i < netTracks.length; i++) {
                if (i === 0) {
                    console.log("[RecPage] First track sample: " +
                                "Title: " + netTracks[i].title +
                                " | Genre: '" + netTracks[i].genre + "'")
                }
                var exists = false
                for (var j = 0; j < recommendationsModel.count; j++) {
                    if (recommendationsModel.get(j).trackId === netTracks[i].trackId) {
                        exists = true
                        break
                    }
                }
                if (!exists) recommendationsModel.append(netTracks[i])
            }
            busyIndicator.running = false
        }
    }

    // Следим за изменением трека в плеере
    Connections {
        target: player
        onCurrentTrackChanged: {
            if (recommendationsPage.status === PageStatus.Active && player.currentTrackId !== "") {
                console.log("[RecPage] Auto-updating recommendations for new track")

                recommendationsPage.currentTrack = {
                    "trackId": player.currentTrackId,
                    "artist": player.currentArtist,
                    "title": player.currentTitle,
                    "genre": player.currentGenre
                }

                reloadRecommendations()
            }
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
    }

    Timer {
        id: debounceTimer
        interval: 800
        repeat: false
        onTriggered: {
            performActualReload()
        }
    }
}

