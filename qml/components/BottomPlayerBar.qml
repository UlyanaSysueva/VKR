import QtQuick 2.0
import Sailfish.Silica 1.0

Rectangle {
    id: root

    anchors.left: parent.left
    anchors.right: parent.right

    property int padding: Theme.paddingMedium
    property int controlsSpacing: Theme.paddingLarge + 18

    height: visible ? Theme.itemSizeExtraLarge : 0

    radius: Theme.paddingMedium
    color: "#DD141414"

    z: 100
    clip: true

    visible: player &&
             (player.currentTitle !== "" || player.isPlaying)

    Behavior on height {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutQuad
        }
    }

    Rectangle {
        id: blurPanel
        anchors.fill: parent
        z: -1

        color: "#CC141414"

        gradient: Gradient {
            GradientStop { position: 0.0; color: "#55FFFFFF" }
            GradientStop { position: 0.5; color: "#22FFFFFF" }
            GradientStop { position: 1.0; color: "#11000000" }
        }

        opacity: 0.9
    }

    property real progressTarget:
        player && player.duration > 0
        ? player.position / player.duration
        : 0

    property real progressAnim: 0
    property bool seeking: false

    Behavior on progressAnim {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    onProgressTargetChanged: {
        if (!seeking) {
            progressAnim = progressTarget
        }
    }

    function setProgressInstant(v) {
        progressAnim = v
    }

    function formatTime(ms) {
        if (!ms || ms <= 0) return "0:00"

        var total = Math.floor(ms / 1000)
        var m = Math.floor(total / 60)
        var s = total % 60

        return m + ":" + (s < 10 ? "0" + s : s)
    }

    Item {
        id: progressContainer

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        anchors.topMargin: 8
        height: 22

        Row {
            id: barRow
            anchors.left: parent.left
            anchors.right: timeLabel.left
            anchors.rightMargin: root.padding
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: 78

                Rectangle {
                    width: 5
                    radius: width / 2

                    property real indexProgress: index / 78.0

                    property real wave:
                        (Math.sin(index * 0.35) + 1) / 2

                    property real baseHeight: 6 + wave * 10

                    property real stepWidth: 1.0 / 78.0

                    height: baseHeight

                    property int activeIndex:
                        Math.floor(root.progressAnim / stepWidth)

                    property bool isCurrent:
                        index === activeIndex

                    property bool isPast:
                        index < activeIndex

                    property real localFill: 0

                    onIsCurrentChanged: {
                        if (isCurrent) {
                            localFill = (root.progressAnim % stepWidth) / stepWidth
                        } else if (isPast) {
                            localFill = 1
                        } else {
                            localFill = 0
                        }
                    }

                    Behavior on localFill {
                        NumberAnimation {
                            duration: 120
                            easing.type: Easing.OutCubic
                        }
                    }

                    color: Theme.highlightColor

                    opacity:
                        isPast ? 0.95 :
                        isCurrent ? (0.2 + localFill * 0.8) :
                        0.15

                    Behavior on opacity {
                        NumberAnimation { duration: 120 }
                    }
                }
            }
        }

        Label {
            id: timeLabel

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            text: (player ? formatTime(player.position) : "0:00")
                  + " / "
                  + (player ? formatTime(player.duration) : "0:00")

            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }

        MouseArea {
            anchors.fill: parent

            onPressed: {
                seeking = true
            }

            onPositionChanged: {
                if (pressed && player && player.duration > 0) {
                        var pos = mouse.x / width * player.duration
                        progressAnim = pos / player.duration
                    }
            }

            onReleased: {
                if (player && player.duration > 0) {
                        var pos = mouse.x / width * player.duration
                        player.seek(pos)
                    }
                    seeking = false
            }

            onClicked: {
                if (player && player.duration > 0) {
                    var pos = mouse.x / width * player.duration
                    player.seek(pos)
                }
            }
        }
    }

    Image {
        id: coverArea

        anchors.left: parent.left
        anchors.leftMargin: root.padding

        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 6

        width: 50
        height: 50

        fillMode: Image.PreserveAspectCrop
        smooth: true

        source: player && player.currentCoverUrl
                ? player.currentCoverUrl
                : "image://theme/icon-m-music"
    }

    Column {
        id: trackInfo

        anchors.left: coverArea.right
        anchors.leftMargin: root.padding

        anchors.right: controlsArea.left
        anchors.rightMargin: root.padding

        anchors.verticalCenter: coverArea.verticalCenter

        spacing: 2

        Label {
            width: parent.width

            text: player && player.currentTitle
               ? player.currentTitle
               : qsTr("Нет трека")

            truncationMode: TruncationMode.Fade
            font.pixelSize: Theme.fontSizeMedium
            font.bold: true
            color: Theme.primaryColor
        }

        Label {
            width: parent.width

            text: player && player.currentArtist
                  ? player.currentArtist
                  : ""

            truncationMode: TruncationMode.Fade
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.secondaryColor
        }
    }

    Row {
        id: controlsArea

        anchors.right: parent.right
        anchors.rightMargin: root.padding + 8
        anchors.verticalCenter: coverArea.verticalCenter
        z: 1

        spacing: root.controlsSpacing

        IconButton {
            width:18
            height:18

            property int playbackMode: !player.shuffle && !player.repeat ? 0
                                       : player.shuffle ? 1
                                       : 2

            icon.source: playbackMode ===0 ? "image://theme/icon-m-transfer"
                                           : playbackMode ===1 ? "image://theme/icon-m-shuffle"
                                                               : "image://theme/icon-m-repeat"

            icon.color: playbackMode !==0 ? Theme.highlightColor : Theme.secondaryColor
            opacity:0.9

            onClicked: {
                if (playbackMode ===0) {
                    player.shuffle = true
                    player.repeat = false
                } else if (playbackMode ===1) {
                    player.shuffle = false
                player.repeat = true
                } else {
                    player.shuffle = false
                    player.repeat = false
                }
            }

             scale: pressed ?0.88 :1.0

            Behavior on scale {
                NumberAnimation { duration:70 }
            }
        }

        IconButton {
            width:18
            height:18

            icon.source: "image://theme/icon-m-previous"
            icon.color: Theme.secondaryColor
            opacity: 0.9

            onClicked: player.playPrevious()

            scale: pressed ? 0.88 : 1.0

            Behavior on scale {
                NumberAnimation { duration: 70 }
            }
        }

        IconButton {
            width: 18
            height: 18

            icon.source: player.isPlaying
                         ? "image://theme/icon-m-pause"
                         : "image://theme/icon-m-play"

            icon.color: Theme.secondaryColor
            opacity: 1.0

            onClicked: player.isPlaying ? player.pause() : player.play()

            scale: pressed ? 0.88 : 1.0

            Behavior on scale {
                NumberAnimation { duration: 70 }
            }
        }

        IconButton {
            width:18
            height:18

            icon.source: "image://theme/icon-m-next"
            icon.color: Theme.secondaryColor
            opacity:0.9

            onClicked: player.playNext()

            scale: pressed ?0.88 :1.0

            Behavior on scale {
                NumberAnimation { duration:70 }
            }
        }

        IconButton {
            width:18
            height:18
            visible: player && player.currentTrackId !== "" && player.currentSource === "jamendo" && !fileDownloader.isDownloaded(player.currentTrackId)
            icon.source: "image://theme/icon-m-download"
            icon.color: Theme.highlightColor
            opacity:0.9

            onClicked: {
                if (player.currentUrl !== "") {
                    fileDownloader.downloadTrack(player.currentUrl, player.currentTrackId, player.currentArtist, player.currentTitle, player.currentCoverUrl)
                }
            }

            scale: pressed ?0.88 :1.0
            Behavior on scale {
                NumberAnimation { duration:70 }
            }
        }

 }
    MouseArea {
        anchors.fill: parent
        z: 0
        onClicked: {
            pageStack.push(Qt.resolvedUrl("../pages/PlayerPage.qml"), {}, PageStackAction.Animated)
        }
    }
}
