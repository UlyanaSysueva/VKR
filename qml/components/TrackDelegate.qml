import QtQuick 2.0
import Sailfish.Silica 1.0

ListItem {

id: trackDelegate

width: ListView.view ? ListView.view.width : parent.width

contentHeight: Theme.itemSizeMedium



property var track: null

property bool isPlaying: false

property int rowId: track && track.rowId ? track.rowId : -1
property string localCoverPath: ""


property string trackId: track && track.trackId ? track.trackId : ""

property bool isSaved: false

property bool showDuration: true

property bool showDownloadButton: false

property bool isDownloaded: false

property bool isDownloading: false

property int downloadPercent:0



signal playClicked(var track)

signal addToPlaylistClicked(var track)

signal infoClicked(var track)

signal removeClicked(var track)

signal deleteClicked(var track)

signal downloadClicked(var track)

signal lyricsClicked(var track)

signal recommendationsClicked(var track)



function updateSavedState() {

if (trackDelegate.trackId !== "") {

isSaved = playlistManager.isTrackSaved(trackDelegate.trackId)

}

if (!isSaved && trackDelegate.track.url && trackDelegate.track.url !== "") {

isSaved = playlistManager.isTrackSavedByUrl(trackDelegate.track.url)

}

}



function updateDownloadState() {

    if (trackId) {
            isDownloaded = fileDownloader.isDownloaded(trackId)
            if (isDownloaded) {
                localCoverPath = fileDownloader.localCoverUrl(trackId)
            }
        } else {
            isDownloaded = false
            localCoverPath = ""
        }

}



function formatDuration(ms) {

if (ms <=0) return ""

var sec = Math.floor(ms /1000)

var min = Math.floor(sec /60)

sec = sec %60

return min + ":" + (sec <10 ? "0" + sec : sec)

}



Image {

id: coverImage

anchors.verticalCenter: parent.verticalCenter

anchors.left: parent.left

anchors.leftMargin: Theme.paddingLarge

width: Theme.iconSizeSmall

height: Theme.iconSizeSmall

fillMode: Image.PreserveAspectCrop

source: {

    if (localCoverPath !== "") return localCoverPath
            return track && track.coverUrl ? track.coverUrl : "image://theme/icon-m-music"
}

cache: false

}




Column {

id: infoColumn

anchors.verticalCenter: parent.verticalCenter

anchors.left: coverImage.right

anchors.leftMargin: Theme.paddingLarge

anchors.right: starButton.left

anchors.rightMargin: Theme.paddingSmall



Label {

width: parent.width

text: track ? track.title || "Unknown" : ""

font.pixelSize: Theme.fontSizeMedium

color: Theme.primaryColor

truncationMode: TruncationMode.Fade

font.bold: isPlaying

}



Label {

width: parent.width

text: track ? track.artist || "" : ""

font.pixelSize: Theme.fontSizeSmall

color: Theme.secondaryColor

truncationMode: TruncationMode.Fade

}

}



Label {

id: durationLabel

anchors.verticalCenter: parent.verticalCenter

anchors.right: downloadArea.visible ? downloadArea.left : starButton.left

anchors.rightMargin: Theme.paddingSmall

text: formatDuration(track ? track.duration ||0 :0)

font.pixelSize: Theme.fontSizeSmall

color: Theme.secondaryColor

visible: showDuration && !isSaved

}



Item {

id: downloadArea

anchors.verticalCenter: parent.verticalCenter

anchors.right: starButton.left

anchors.rightMargin: Theme.paddingSmall

width: Theme.iconSizeSmall

height: Theme.iconSizeSmall

visible: showDownloadButton && track && track.trackId && !isDownloaded



IconButton {

id: downloadButton

anchors.fill: parent

visible: !isDownloading

icon.source: "image://theme/icon-m-download"

icon.color: Theme.secondaryColor

opacity:0.7

onClicked: downloadClicked(track)

scale: pressed ?0.88 :1.0



Behavior on scale {

NumberAnimation { duration:70 }

}

}



BusyIndicator {

anchors.fill: parent

visible: isDownloading

running: visible

size: BusyIndicatorSize.Small

}

}



IconButton {

id: starButton

anchors.verticalCenter: parent.verticalCenter

anchors.right: menuButton.left

anchors.rightMargin: Theme.paddingSmall

z:10

icon.source: isSaved

? "image://theme/icon-m-favorite-selected"

: "image://theme/icon-m-favorite"

icon.color: isSaved

? Theme.primaryColor

: Theme.secondaryColor

opacity: isSaved ?1.0 :0.5



onClicked: {

if (isSaved) {

playlistManager.removeSavedTrack(trackId)

} else {

playlistManager.saveTrack(track)

}

}



scale: pressed ?0.88 :1.0



Behavior on scale {

NumberAnimation { duration:70 }

}

}



IconButton {

id: menuButton

anchors.verticalCenter: parent.verticalCenter

anchors.right: parent.right

anchors.rightMargin: Theme.paddingLarge

icon.source: "image://theme/icon-m-menu"

onClicked: {

trackDelegate.openMenu()

}

}



menu: Component {

ContextMenu {

MenuItem {

text: qsTr("Информация")

onClicked: infoClicked(trackDelegate.track)

}

MenuItem {

text: qsTr("Текст песни")

onClicked: lyricsClicked(trackDelegate.track)

}

MenuItem {

text: qsTr("Похожие")

onClicked: recommendationsClicked(trackDelegate.track)

}

MenuItem {

text: qsTr("Удалить")

onClicked: deleteClicked(trackDelegate.track)

}

MenuItem {

text: qsTr("Добавить в плейлист")

onClicked: addToPlaylistClicked(trackDelegate.track)

}

MenuItem {

text: qsTr("Удалить из плейлиста")

visible: rowId >0

onClicked: removeClicked(trackDelegate.track)

}

}

}







onTrackIdChanged: {

updateSavedState()

updateDownloadState()

}



Component.onCompleted: {

updateSavedState()

updateDownloadState()

}



onClicked: playClicked(trackDelegate.track)



Connections {

target: playlistManager

onTrackSavedChanged: {

if (trackDelegate.trackId === trackId) {

isSaved = saved

}

}

}



Connections {

target: fileDownloader

onDownloadProgress: {

        if (trackDelegate.trackId === trackId) {
                    isDownloading = true
                }

}



onDownloadFinished: {

if (trackDelegate.trackId === trackId) {

isDownloading = false

isDownloaded = true

localCoverPath = fileDownloader.localCoverUrl(trackId)

}

}



onDownloadError: {

if (trackDelegate.trackId === trackId) {

isDownloading = false

}

}

}

}
