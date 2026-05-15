import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
 id: root

 property var track: null

 SilicaListView {
 anchors.fill: parent
 model: playlistManager.playlistNames

 header: DialogHeader {
 title: qsTr("Добавить в плейлист")
 }

 delegate: BackgroundItem {
 id: delegateItem
 width: parent.width
 height: Theme.itemSizeMedium

 property int playlistId: playlistManager.playlistIds[index]

 Label {
 anchors.verticalCenter: parent.verticalCenter
 anchors.left: parent.left
 anchors.leftMargin: Theme.paddingLarge
 anchors.right: parent.right
 anchors.rightMargin: Theme.paddingLarge
 text: modelData
 color: Theme.primaryColor
 font.pixelSize: Theme.fontSizeMedium
 truncationMode: TruncationMode.Fade
 }

 onClicked: {
 if (track && !playlistManager.isTrackInPlaylist(playlistId, track.trackId)) {
 playlistManager.addTrackToPlaylist(playlistId, track)
 }
 root.accept()
 }
 }

 VerticalScrollDecorator {}
 }
}
