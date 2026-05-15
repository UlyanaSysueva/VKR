import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 id: libraryPage
 allowedOrientations: Orientation.All

 SilicaListView {
 id: listView
 anchors.top: parent.top
 anchors.left: parent.left
 anchors.right: parent.right
 anchors.bottom: bottomBar.top

 header: PageHeader {
 title: qsTr("Медиатека")
 }

 model: ListModel {
 ListElement { name: "Локальные файлы"; icon: "image://theme/icon-m-folder"; page: "LocalMusicPage" }
 ListElement { name: "Jamendo"; icon: "image://theme/icon-m-cloud"; page: "JamendoPage" }
 ListElement { name: "Рекомендации"; icon: "image://theme/icon-m-like"; page: "RecommendationsPage" }
 ListElement { name: "Плейлисты"; icon: "image://theme/icon-m-list"; page: "PlaylistsPage" }
 ListElement { name: "Сохранённые треки"; icon: "image://theme/icon-m-favorite"; page: "SavedTracksPage" }
 }

 delegate: BackgroundItem {
 id: delegateItem
 width: parent.width
 height: Theme.itemSizeLarge

 Row {
 anchors.verticalCenter: parent.verticalCenter
 anchors.left: parent.left
 anchors.leftMargin: Theme.paddingLarge
 spacing: Theme.paddingLarge

 Image {
 anchors.verticalCenter: parent.verticalCenter
 source: model.icon
 width: Theme.iconSizeMedium
 height: Theme.iconSizeMedium
 }

 Label {
 anchors.verticalCenter: parent.verticalCenter
 text: model.name
 font.pixelSize: Theme.fontSizeLarge
 color: delegateItem.highlighted ? Theme.highlightColor : Theme.primaryColor
 }
 }

 onClicked: {
 console.log("Opening page:", model.page)
 if (model.page === "RecommendationsPage") {
 var allTracks = []
 var saved = playlistManager.getSavedTracks()
 for (var i =0; i < saved.length; i++) allTracks.push(saved[i])
 var local = localMusic.getLocalTracks()
 for (var j =0; j < local.length; j++) allTracks.push(local[j])

 var currentTrackObj = null
 if (player.currentTitle !== "") {
 currentTrackObj = {
 "trackId": player.currentTrackId,
 "title": player.currentTitle,
 "artist": player.currentArtist,
 "album": player.currentAlbum
 }
 }
 pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), {
    "currentTrack": currentTrackObj,
    "sourceTracks": allTracks
})
 } else {
 pageStack.push(Qt.resolvedUrl(model.page + ".qml"))
 }
 }
 }

 VerticalScrollDecorator {}
 }

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 }
}
