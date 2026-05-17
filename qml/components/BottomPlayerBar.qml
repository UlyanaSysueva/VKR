import QtQuick 2.0
import Sailfish.Silica 1.0

Rectangle {
    id: root

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 16
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 20 // Чуть выше для "воздуха"

    readonly property color c_accent_orange: "#B97842"
    readonly property color c_accent_light: "#E3AB78"
    readonly property color c_text_gold: "#F6EADF"
    readonly property color c_dark_roast: "#1A1411"

    readonly property int sidePadding: 24
    readonly property real currentProgress: player && player.duration > 0 ? player.position / player.duration : 0

    height: visible ? 140 : 0 // Немного увеличили высоту для баланса
    radius: 35
    visible: !!player && player.currentTrackId !== ""

    // Матовый темный фон без лишнего глянца
    color: Qt.rgba(26/255, 20/255, 17/255, 0.95)

    // Тонкая стильная рамка
    border.width: 1
    border.color: Qt.rgba(185/255, 120/255, 66/255, 0.2)

    z: 100

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: pageStack.push(Qt.resolvedUrl("../pages/PlayerPage.qml"), {}, PageStackAction.Animated)
    }

    // --- ВЕРХНИЙ БЛОК: ВОЛНА ПРОГРЕССА ---
    Item {
        id: progressContainer
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        height: 25

        Row {
            id: waveRow
            anchors.left: parent.left
            anchors.leftMargin: root.sidePadding
            anchors.right: timeLabel.left
            anchors.rightMargin: 15
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            clip: true

            Repeater {
                id: waveRepeater
                model: Math.floor((waveRow.width + waveRow.spacing) / (5 + waveRow.spacing))
                Rectangle {
                    width: 5
                    radius: 2
                    property real wave: (Math.sin(index * 0.4) + 1) / 2
                    height: 4 + (wave * 16)

                    property bool isPast: index / waveRepeater.count < root.currentProgress

                    // Цвета волны в стиле Dark Roast
                    color: isPast ? root.c_accent_orange : "#3D2E26"
                    opacity: isPast ? 1.0 : 0.6

                    Behavior on color { ColorAnimation { duration: 200 } }
                }
            }
        }

        Label {
            id: timeLabel
            anchors.right: parent.right
            anchors.rightMargin: root.sidePadding
            anchors.verticalCenter: parent.verticalCenter
            text: formatTime(player.position)
            color: root.c_accent_orange
            font.pixelSize: Theme.fontSizeTiny
            font.bold: true
        }

        MouseArea {
            anchors.fill: waveRow
            onClicked: if (player && player.duration > 0) player.seek((mouse.x / width) * player.duration)
        }
    }

    // --- НИЖНИЙ БЛОК: ИНФО + УПРАВЛЕНИЕ ---
    Item {
        anchors.top: progressContainer.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.sidePadding
        anchors.topMargin: 5

        // Обложка
        Rectangle {
            id: coverContainer
            width: 56; height: 56
            radius: 14
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            color: "#000000"
            clip: true

            Image {
                anchors.fill: parent
                source: player && player.currentCoverUrl ? player.currentCoverUrl : "image://theme/icon-m-music"
                fillMode: Image.PreserveAspectCrop
                smooth: true
            }
        }

        // Текст трека (Укрупненный)
        Column {
            id: trackText
            anchors.left: coverContainer.right
            anchors.leftMargin: 18
            anchors.right: controls.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Label {
                width: parent.width
                text: player.currentTitle || qsTr("Нет трека")
                color: c_text_gold
                font.bold: true
                font.pixelSize: Theme.fontSizeMedium // Больше читаемости
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                text: player.currentArtist || ""
                color: "#8E7A6D"
                font.pixelSize: Theme.fontSizeExtraSmall
                elide: Text.ElideRight
            }
        }

        // Кнопки управления
        Row {
            id: controls
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            IconButton {
                width: 44; height: 44
                icon.source: player.shuffle ? "image://theme/icon-m-shuffle" : "image://theme/icon-m-repeat"
                icon.palette.primaryColor: (player.shuffle || player.repeat) ? c_accent_orange : "#6D5B50"
                onClicked: {
                    if (player.shuffle) { player.shuffle = false; player.repeat = true; }
                    else if (player.repeat) { player.repeat = false; }
                    else { player.shuffle = true; }
                }
            }

            IconButton {
                width: 44; height: 44
                icon.source: "image://theme/icon-m-previous"
                icon.palette.primaryColor: c_text_gold
                onClicked: player.playPrevious()
            }

            IconButton {
                width: 54; height: 54 // Самая большая кнопка
                icon.source: player.isPlaying ? "image://theme/icon-m-pause" : "image://theme/icon-m-play"
                icon.palette.primaryColor: c_accent_light
                onClicked: player.isPlaying ? player.pause() : player.play()
            }

            IconButton {
                width: 44; height: 44
                icon.source: "image://theme/icon-m-next"
                icon.palette.primaryColor: c_text_gold
                onClicked: player.playNext()
            }
        }
    }

    function formatTime(ms) {
        if (!ms || ms <= 0) return "0:00"
        var total = Math.floor(ms / 1000)
        var m = Math.floor(total / 60)
        var s = total % 60
        return m + ":" + (s < 10 ? "0" + s : s)
    }
}
