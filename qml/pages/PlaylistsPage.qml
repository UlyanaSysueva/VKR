import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 id: playlistsPage
 allowedOrientations: Orientation.All

 property int editingIndex: -1

 SilicaListView {
 id: listView
 anchors.top: parent.top
 anchors.left: parent.left
 anchors.right: parent.right
 anchors.bottom: bottomBar.top
 model: playlistManager.playlistNames

 header: PageHeader {
 title: qsTr("Плейлисты")
 }

 ViewPlaceholder {
 enabled: listView.count ===0
 text: qsTr("Нет плейлистов")
 hintText: qsTr("Нажмите + для создания")
 }

 delegate: BackgroundItem {
 id: playlistItem
 width: parent.width
 height: Theme.itemSizeMedium

 property bool isEditing: index === editingIndex

 Label {
 id: nameLabel
 anchors.verticalCenter: parent.verticalCenter
 anchors.left: parent.left
 anchors.leftMargin: Theme.paddingLarge
 anchors.right: menuBtn.left
 anchors.rightMargin: Theme.paddingMedium
 text: modelData
 color: playlistItem.highlighted ? Theme.highlightColor : Theme.primaryColor
 font.pixelSize: Theme.fontSizeMedium
 truncationMode: TruncationMode.Fade
 visible: !isEditing
 }

 TextField {
 id: editField
 anchors.verticalCenter: parent.verticalCenter
 anchors.left: parent.left
 anchors.leftMargin: Theme.paddingLarge
 anchors.right: menuBtn.left
 anchors.rightMargin: Theme.paddingMedium
 text: modelData
 visible: isEditing

 onVisibleChanged: {
 if (visible) {
 forceActiveFocus()
 selectAll()
 }
 }

 onFocusChanged: {
 if (!focus && isEditing) {
 editingIndex = -1
 }
 }

 Keys.onReturnPressed: {
 var pid = playlistManager.playlistIds[index]
 playlistManager.renamePlaylist(pid, text)
 editingIndex = -1
 }

 Keys.onEnterPressed: {
 var pid = playlistManager.playlistIds[index]
 playlistManager.renamePlaylist(pid, text)
 editingIndex = -1
 }
 }

 IconButton {
 id: menuBtn
 anchors.verticalCenter: parent.verticalCenter
 anchors.right: parent.right
 anchors.rightMargin: Theme.paddingLarge
 icon.source: "image://theme/icon-m-menu"
 onClicked: {
 itemMenu.open(playlistItem)
 }
 }

 ContextMenu {
 id: itemMenu

 MenuItem {
 text: qsTr("Переименовать")
 onClicked: {
 editingIndex = index
 }
 }

 MenuItem {
 text: qsTr("Удалить")
 onClicked: {
 var pid = playlistManager.playlistIds[index]
 playlistManager.deletePlaylist(pid)
 if (editingIndex === index) {
 editingIndex = -1
 }
 }
 }
 }

 onClicked: {
 if (isEditing) {
 editingIndex = -1
 } else {
 playlistManager.loadPlaylist(playlistManager.playlistIds[index])
 pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"))
 }
 }
 }

 VerticalScrollDecorator {}
 }

 // FAB
 Rectangle {
 id: fab
 anchors.right: parent.right
 anchors.rightMargin: Theme.paddingLarge *3
 anchors.bottom: bottomBar.top
 anchors.bottomMargin: Theme.paddingLarge
 width: Theme.iconSizeMedium + Theme.paddingMedium
 height: width
 radius: width /2
 color: Theme.highlightBackgroundColor
 opacity:0.9

 IconButton {
 anchors.centerIn: parent
 icon.source: "image://theme/icon-m-add"
 icon.color: Theme.primaryColor
 onClicked: {
 var newName = qsTr("Новый плейлист") + " " + (playlistManager.playlistNames.length +1)
 if (playlistManager.createPlaylist(newName)) {
 editingIndex = playlistManager.playlistNames.length -1
 }
 }
 }
 }

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 }
}


