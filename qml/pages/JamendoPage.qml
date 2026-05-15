import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: jamendoPage

    allowedOrientations: Orientation.All

 property var currentTrackId:
        player ? (player.currentTrackId || "") : ""

    property string apiError: ""
    property string downloadStatus: ""

    property int initialLimit:20
    property int loadMoreLimit:15
    property int nextOffset:0
    property int lastRequestedLimit:0
    property string currentQuery: ""
    property bool hasMore: true
    property bool loadingMore: false
    property int initialOffset:0

    function trackExists(trackId) {
        for (var i =0; i < jamendoTracksModel.count; i++) {
            if (jamendoTracksModel.get(i).trackId === trackId)
            return true
        }
        return false
    }

    function updatePlayerQueue() {
        var queue = []
        for (var i =0; i < jamendoTracksModel.count; i++) {
            var item = jamendoTracksModel.get(i)
            if (!item.url) continue
            queue.push({
                "trackId": item.trackId,
                "title": item.title,
                "artist": item.artist,
                "album": item.album,
                "url": item.url,
                "coverUrl": item.coverUrl || "",
                "duration": item.duration ||0,
                "source": item.source || "jamendo"
            })
        }
        if (queue.length >0) {
            player.setQueue(queue)
        }
    }

    SilicaListView {
        id: listView

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            bottom: bottomBar.top
        }

        model: jamendoTracksModel
        clip: true

        header: Column {
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: qsTr("Jamendo")
            }

            SearchField {
                id: searchField
                width: parent.width
                placeholderText: qsTr("Поиск треков...")

                onTextChanged: {
                    var trimmedText = text.trim()
                    if (trimmedText === currentQuery) return;

                    apiError = ""
                    jamendoApi.reset()
                    jamendoTracksModel.clear()
                    nextOffset =0
                    hasMore = true
                    loadingMore = false
                    currentQuery = trimmedText

                    if (currentQuery.length >2) {
                        lastRequestedLimit = initialLimit
                        jamendoApi.searchTracksOffset(currentQuery,0, initialLimit)
                    } else if (currentQuery.length ===0) {
                        if (jamendoPage.status === PageStatus.Active) {
                            lastRequestedLimit = initialLimit
                            jamendoApi.getTracksOffset(0, initialLimit)
                        }
                    }
                }
            }

            SectionHeader {
                text: qsTr("Треки")
            }
        }

        ViewPlaceholder {
            enabled:
                jamendoTracksModel.count ===0 && !jamendoApi.loading

            text: apiError
                  ? qsTr("Ошибка: %1").arg(apiError)
                  : qsTr("Нет треков")

            hintText: apiError
                      ? qsTr("Проверьте подключение к интернету")
                      : qsTr("Введите запрос или выберите категорию")
        }

        delegate: TrackDelegate {
            width: ListView.view.width

            track: ({
                "trackId": model.trackId,
                "title": model.title,
                "artist": model.artist,
                "album": model.album,
                "url": model.url,
                "coverUrl": model.coverUrl || "",
                "duration": model.duration ||0,
                "source": model.source || "jamendo"
            })

            showDuration: false
            showDownloadButton: true

            isPlaying:
            currentTrackId === track.trackId &&
            player.isPlaying

            onPlayClicked: {
                console.log("[Jamendo] play clicked:", track)

                if (!track.url || track.url === "") {
                    console.log("[Jamendo] no URL")
                    return
                }

                console.log("[Jamendo] play:", track.trackId, track.title, track.url)

                if (player.currentTitle === track.title && player.isPlaying) {
                    player.pause()
                    return
                }

                player.playTrackAt(model.index)
            }

            onAddToPlaylistClicked: {
                pageStack.push(
                    Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"),
                    { "track": track }
                )
            }

            onInfoClicked: {
                pageStack.push(
                    Qt.resolvedUrl("../components/TrackInfoDialog.qml"),
                    { "track": track }
                )
            }

            onDownloadClicked: {
                console.log("[Jamendo] download:", track.trackId, track.title)
                if (track.url && track.url !== "") {
                    fileDownloader.downloadTrack(track.url, track.trackId, track.artist, track.title, track.coverUrl)
                }
            }

            onDeleteClicked: {
                console.log("[Jamendo] delete from list:", track.trackId)
                for (var i =0; i < jamendoTracksModel.count; i++) {
                    if (jamendoTracksModel.get(i).trackId === track.trackId) {
                        jamendoTracksModel.remove(i)
                        break
                    }
                }
                updatePlayerQueue()
            }

            onLyricsClicked: {
                pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            }

            onRecommendationsClicked: {
                pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            }
        }

        VerticalScrollDecorator {}

        footer: Item {
            width: listView.width
            height: loadingMore ? Theme.itemSizeLarge :0
            visible: loadingMore

            BusyIndicator {
                anchors.centerIn: parent
                running: loadingMore
                size: BusyIndicatorSize.Small
            }
        }

        onContentYChanged: {
            console.log("[Scroll] raw: contentY=" + contentY
                        + " contentHeight=" + contentHeight
                        + " height=" + height)

            if (loadingMore || !hasMore || jamendoApi.loading || jamendoTracksModel.count === 0) return

            var remainingSpace = contentHeight - (contentY + height)

            console.log("[Scroll] remainingSpace=" + remainingSpace)

            if (remainingSpace < 500) {
                console.log("[Scroll] Near bottom. Remaining space:", remainingSpace)
                loadMore()
            }
        }
    }

    ListModel {
        id: jamendoTracksModel
    }

    Connections {
        target: fileDownloader

        onDownloadFinished: {
            var trackTitle = ""
            for (var i =0; i < jamendoTracksModel.count; i++) {
                var t = jamendoTracksModel.get(i)
                if (t.trackId === trackId) {
                    trackTitle = t.title
                    break
                }
            }
            downloadStatus = (trackTitle || trackId) + " скачан"
        }

        onDownloadError: {
            var trackTitle = ""
            for (var i =0; i < jamendoTracksModel.count; i++) {
                var t = jamendoTracksModel.get(i)
                if (t.trackId === trackId) {
                    trackTitle = t.title
                    break
                }
            }
            downloadStatus = "Ошибка загрузки " + (trackTitle || trackId)
        }
    }

    Connections {
        target: jamendoApi

        onTracksReceived: {
            loadingMore = false
            console.log("QML: tracks received", tracks.length)

            apiError = ""

            var addedCount =0

            for (var i =0; i < tracks.length; i++) {
                var t = tracks[i]

                if (!t.url || t.url === "") {
                    console.log("[Jamendo] skip no url:", t.title)
                    continue
                }

                if (!trackExists(t.trackId)) {
                    jamendoTracksModel.append(t)
                    addedCount++
                } else {
                    console.log("[Jamendo] skip duplicate:", t.trackId)
                }
            }

            nextOffset += lastRequestedLimit

            if (tracks.length < lastRequestedLimit) {
                hasMore = false
            }

            updatePlayerQueue()
        }

        onErrorOccurred: {
            loadingMore = false
            apiError = error
            if (jamendoTracksModel.count ===0) {
                hasMore = false
            }
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: jamendoApi.loading && jamendoTracksModel.count ===0
        visible: running
        size: BusyIndicatorSize.Large
    }

    Label {
        id: statusLabel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.itemSizeExtraLarge + Theme.paddingLarge
        text: downloadStatus
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.highlightColor
        visible: downloadStatus !== ""

        Timer {
            id: statusTimer
            interval:3000
            onTriggered: downloadStatus = ""
        }

        onVisibleChanged: {
            if (visible) statusTimer.start()
        }
    }

    Component.onCompleted: {
        console.log("[JamendoPage] onCompleted")
        jamendoApi.reset()
        jamendoTracksModel.clear()

        nextOffset = 0
        hasMore = true
        loadingMore = false
        currentQuery = ""

        lastRequestedLimit = initialLimit
        jamendoApi.getTracksOffset(0, initialLimit)
    }

    Component.onDestruction: {
        console.log("[JamendoPage] onDestruction")
    }

    function loadMore() {
        if (loadingMore || !hasMore || jamendoApi.loading){
            console.log("[loadMore] Blocked: loadingMore=" + loadingMore + " hasMore=" + hasMore)
            return
        }
        console.log("[loadMore] Execution started for offset:", nextOffset)
        loadingMore = true
        lastRequestedLimit = loadMoreLimit
        console.log("[loadMore] Fetching next batch. Offset:", nextOffset, "limit:", loadMoreLimit)
            if (currentQuery.length >0) {
            jamendoApi.searchTracksOffset(currentQuery, nextOffset, loadMoreLimit)
        } else {
            jamendoApi.getTracksOffset(nextOffset, loadMoreLimit)
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
    }
}
