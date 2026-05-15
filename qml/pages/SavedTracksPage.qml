import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 id: savedTracksPage
 allowedOrientations: Orientation.All

 SilicaListView {
 id: listView
 anchors.top: parent.top
 anchors.left: parent.left
 anchors.right: parent.right
 anchors.bottom: bottomBar.top
 model: savedTracksModel

 header: PageHeader {
 title: qsTr("Сохранённые треки")
 }

 ViewPlaceholder {
 enabled: savedTracksModel.count ===0
 text: qsTr("Нет сохранённых треков")
 hintText: qsTr("Сохраняйте треки с других страниц")
 }

 delegate: TrackDelegate {
 track: {
 "trackId": model.trackId,
 "title": model.title,
 "artist": model.artist,
 "album": model.album,
 "url": model.url,
 "coverUrl": model.coverUrl || "",
 "duration": model.duration ||0,
 "source": model.source || ""
 }
 isPlaying: currentTrackId === model.trackId && player.isPlaying
 onPlayClicked: {
 if (player.currentTitle === model.title && player.isPlaying) {
 player.pause()
 } else {
 var queue = []
 var targetTrackId = model.trackId
 for (var i =0; i < savedTracksModel.count; i++) {
 var item = savedTracksModel.get(i)
 queue.push({
 "trackId": item.trackId,
 "title": item.title,
 "artist": item.artist,
 "album": item.album,
 "url": item.url,
 "coverUrl": item.coverUrl || "",
 "duration": item.duration ||0,
 "source": item.source || ""
 })
 }
 player.setQueue(queue)
 if (player.shuffle) {
 var idx = player.findTrackIndex(targetTrackId)
 if (idx >=0) {
 player.playTrackAt(idx)
 return
 }
 }
 player.playTrackAt(index)
 }
 }
 onAddToPlaylistClicked: {
 pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"),
 { "track": track })
 }
 onInfoClicked: {
 var dialog = pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"),
 { "track": track })
 }

 onDeleteClicked: {
 console.log("[Saved] delete:", track.trackId)
 playlistManager.removeSavedTrack(track.trackId)
 }

 onLyricsClicked: {
 pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
 }
 }

 VerticalScrollDecorator {}
 }

 ListModel {
 id: savedTracksModel
 }

 property var currentTrackId: player ? (player.currentTrackId || "") : ""

 function reloadSavedTracks() {
 var tracks = playlistManager.getSavedTracks()
 savedTracksModel.clear()
 for (var i =0; i < tracks.length; i++) {
 savedTracksModel.append(tracks[i])
 }
 }

 Component.onCompleted: {
 reloadSavedTracks()
 }

 onStatusChanged: {
 if (status === PageStatus.Active) {
 reloadSavedTracks()
 }
 }

 Connections {
    target: playlistManager

    onSavedTracksChanged: {
        reloadSavedTracks()
    }
}

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 }
}
