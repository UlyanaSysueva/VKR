import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 id: localMusicPage
 allowedOrientations: Orientation.All

 property var currentTrackId: player ? (player.currentTrackId || "") : ""

 SilicaListView {
 id: listView
 anchors.top: parent.top
 anchors.left: parent.left
 anchors.right: parent.right
 anchors.bottom: bottomBar.top
 model: localTracksModel

 header: PageHeader {
 title: qsTr("Локальные файлы")
 }

 ViewPlaceholder {
 enabled: localTracksModel.count ===0 && !localMusic.scanning
 text: qsTr("Локальные треки не найдены")
 hintText: qsTr("Сканирование папок с музыкой...")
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
 "source": model.source || "local"
 }
 isPlaying: currentTrackId === model.trackId && player.isPlaying
 onPlayClicked: {
 if (player.currentTitle === model.title && player.isPlaying) {
 player.pause()
 } else {
 var queue = []
 var targetTrackId = model.trackId
 for (var i =0; i < localTracksModel.count; i++) {
 var item = localTracksModel.get(i)
 queue.push({
 "trackId": item.trackId,
 "title": item.title,
 "artist": item.artist,
 "album": item.album,
 "url": item.url,
 "coverUrl": item.coverUrl || "",
 "duration": item.duration ||0,
 "source": item.source || "local"
 })
 }
 player.setQueue(queue)
 // Если shuffle включен, ищем трек в перемешанной очереди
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
 console.log("[Local] delete:", track.trackId)
 var removed = localMusic.deleteLocalTrack(track.trackId)
 if (removed) {
 for (var i =0; i < localTracksModel.count; i++) {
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

 ListModel {
 id: localTracksModel
 }

 Connections {
 target: localMusic
 onScanFinished: {
 console.log("Scan finished, tracks count:", tracks.length)
 localTracksModel.clear()
 for (var i =0; i < tracks.length; i++) {
 console.log("Track", i, ":", tracks[i].title, "cover:", tracks[i].coverUrl || "none")
 localTracksModel.append(tracks[i])
 }
 console.log("Model count after scan:", localTracksModel.count)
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
 console.log("LocalMusicPage completed, starting scan")
 localMusic.scanMusicFolders()
 console.log("scanMusicFolders called")
 }

 function logTrackCovers() {
 for (var i =0; i < localTracksModel.count; i++) {
 var t = localTracksModel.get(i)
 console.log("Track", i, "coverUrl:", t.coverUrl || "EMPTY")
 }
 }

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 }
}
