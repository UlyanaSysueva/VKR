import QtQuick 2.0
import Sailfish.Silica 1.0

Rectangle {
    id: root

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 16
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 20

    // Доступ к глобальным цветам темы
    readonly property bool isDark: appWindow.isDark
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accent_soft: appWindow.c_accentSoft
    readonly property color c_text_main: appWindow.c_textPrimary
    readonly property color c_text_dim: appWindow.c_textSecondary

    // Специальные матовые фоны для бара (избегаем #000 и #FFF)
    readonly property color bg_color: isDark ? "#1A1411" : "#F2E8DF"
    readonly property color border_color: isDark ? Qt.rgba(185/255, 120/255, 66/255, 0.2) : Qt.rgba(130/255, 80/255, 45/255, 0.15)

    readonly property int sidePadding: 24
    readonly property real currentProgress: player && player.duration > 0 ? player.position / player.duration : 0

    height: visible ? 140 : 0
    radius: 35
    visible: !!player && player.currentTrackId !== ""

    // Матовый адаптивный фон
    color: bg_color

    // Тонкая стильная рамка
    border.width: 1
    border.color: border_color

    z: 100

    // Анимация смены цвета при переключении темы
    Behavior on color { ColorAnimation { duration: 400 } }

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

                    // Адаптивные цвета волны
                    color: isPast ? root.c_accent : (isDark ? "#3D2E26" : "#D6C4B5")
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
            color: root.c_accent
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

        // Обложка с мягким закруглением
        Rectangle {
            id: coverContainer
            width: 56; height: 56
            radius: 14
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            color: isDark ? "#0F0B09" : c_accent_soft
            clip: true

            Image {
                anchors.fill: parent
                source: player && player.currentCoverUrl ? player.currentCoverUrl : "image://theme/icon-m-music"
                fillMode: Image.PreserveAspectCrop
                smooth: true
            }
        }

        // Текст трека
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
                color: root.c_text_main
                font.bold: true
                font.pixelSize: Theme.fontSizeMedium
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                text: player.currentArtist || ""
                color: root.c_text_dim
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
                icon.color: (player.shuffle || player.repeat) ? root.c_accent : root.c_text_dim
                onClicked: {
                    if (player.shuffle) { player.shuffle = false; player.repeat = true; }
                    else if (player.repeat) { player.repeat = false; }
                    else { player.shuffle = true; }
                }
            }

            IconButton {
                width: 44; height: 44
                icon.source: "image://theme/icon-m-previous"
                icon.color: root.c_accent_soft
                onClicked: player.playPrevious()
            }

            IconButton {
                width: 44; height: 44
                icon.source: player.isPlaying ? "image://theme/icon-m-pause" : "image://theme/icon-m-play"
                icon.color: root.c_accent_soft
                onClicked: player.isPlaying ? player.pause() : player.play()
            }

            IconButton {
                width: 44; height: 44
                icon.source: "image://theme/icon-m-next"
                icon.color: root.c_accent_soft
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
