import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 id: playlistPage
 allowedOrientations: Orientation.All

 property var currentTrackId: player ? (player.currentTrackId || "") : ""

 SilicaListView {
 id: listView
 anchors.top: parent.top
 anchors.left: parent.left
 anchors.right: parent.right
 anchors.bottom: bottomBar.top
 model: playlistManager.currentPlaylistTracks

 header: PageHeader {
 title: playlistManager.currentPlaylistName || qsTr("Плейлист")
 }

 ViewPlaceholder {
 enabled: listView.count ===0
 text: qsTr("Нет треков")
 hintText: qsTr("Добавьте треки с других страниц")
 }

 delegate: TrackDelegate {
 track: {
 "rowId": modelData.rowId || -1,
 "trackId": modelData.trackId || "",
 "title": modelData.title || "",
 "artist": modelData.artist || "",
 "album": modelData.album || "",
 "url": modelData.url || "",
 "coverUrl": modelData.coverUrl || "",
 "duration": modelData.duration ||0,
 "source": modelData.source || ""
 }
 isPlaying: currentTrackId === (modelData.trackId || "") && player.isPlaying
 onPlayClicked: {
 if (player.currentTitle === modelData.title && player.isPlaying) {
 player.pause()
 } else {
 var queue = []
 var targetTrackId = modelData.trackId || ""
 var tracks = playlistManager.currentPlaylistTracks
 for (var i =0; i < tracks.length; i++) {
 var item = tracks[i]
 queue.push({
 "trackId": item.trackId || "",
 "title": item.title || "",
 "artist": item.artist || "",
 "album": item.album || "",
 "url": item.url || "",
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
 onRemoveClicked: {
 if (modelData.rowId >0) {
 playlistManager.removeTrackFromPlaylist(playlistManager.currentPlaylistId, modelData.rowId)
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
 console.log("[Playlist] delete:", track.trackId)
 if (track.rowId >0) {
 playlistManager.removeTrackFromPlaylist(playlistManager.currentPlaylistId, track.rowId)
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

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 }
}
