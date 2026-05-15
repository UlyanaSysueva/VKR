import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: coverRoot

    Column {
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingMedium
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.paddingMedium
        anchors.rightMargin: Theme.paddingMedium
        spacing:2

        Label {
            width: parent.width
            text: player && player.currentTitle
                  ? player.currentTitle
                  : qsTr("Нет трека")
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.primaryColor
            truncationMode: TruncationMode.Fade
            horizontalAlignment: Text.AlignHCenter
        }

        Label {
        width: parent.width
        text: player && player.currentArtist
            ? player.currentArtist
            : ""
        font.pixelSize: Theme.fontSizeTiny
        color: Theme.secondaryColor
        truncationMode: TruncationMode.Fade
        horizontalAlignment: Text.AlignHCenter
        }
    }

    Image {
        anchors.centerIn: parent
        width: Theme.iconSizeLarge
        height: Theme.iconSizeLarge
        fillMode: Image.PreserveAspectCrop
        smooth: true
        source: {
            if (player && player.currentTrackId !== "") {
                if (fileDownloader.isDownloaded(player.currentTrackId)) {
                    var local = fileDownloader.localCoverUrl(player.currentTrackId)
                    if (local !== "") return local
                }
                if (player.currentCoverUrl) return player.currentCoverUrl
            }
            return "image://theme/icon-m-music"
        }
    }

    CoverActionList {
        id: coverActions

        CoverAction {
            iconSource: "image://theme/icon-m-previous"
            onTriggered: player.playPrevious()
        }

        CoverAction {
            iconSource: player && player.isPlaying
                        ? "image://theme/icon-m-pause"
                        : "image://theme/icon-m-play"
            onTriggered: {
                if (player && player.isPlaying) {
                    player.pause()
                } else {
                    player.play()
                }
            }
        }

        CoverAction {
            iconSource: "image://theme/icon-m-next"
            onTriggered: player.playNext()
        }

        CoverAction {
            iconSource: "image://theme/icon-m-media-playlists"
            onTriggered: {
                __window.activate()
            }
        }
    }
}
