import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: controlsRoot
    width: parent.width
    height: Theme.itemSizeExtraLarge * 1.4

    // Используем контекстный объект player из C++

    Rectangle {
        anchors.centerIn: parent
        width: controlsRow.width + Theme.paddingLarge * 2
        height: Theme.itemSizeExtraLarge
        radius: height / 2
        color: Theme.rgba(Theme.highlightColor, 0.1) // Лучше использовать цвета темы
        border.width: 1
        border.color: Theme.rgba(Theme.highlightColor, 0.2)
    }

    Row {
        id: controlsRow
        anchors.centerIn: parent
        spacing: Theme.paddingLarge * 1.2

        // Кнопка Shuffle
        IconButton {
            icon.source: player.shuffle
                         ? "image://theme/icon-m-shuffle-on"
                         : "image://theme/icon-m-shuffle"
            icon.color: player.shuffle ? Theme.highlightColor : Theme.secondaryColor
            width: Theme.itemSizeMedium
            height: Theme.itemSizeMedium
            onClicked: player.shuffle = !player.shuffle
        }

        // Кнопка Previous
        IconButton {
            icon.source: "image://theme/icon-m-previous"
            // ИСПРАВЛЕНО: используем icon.width/height вместо iconSize
            icon.width: Theme.iconSizeLarge
            icon.height: Theme.iconSizeLarge
            width: Theme.itemSizeLarge
            height: Theme.itemSizeLarge
            onClicked: player.playPrevious()

            scale: pressed ? 0.9 : 1.0
            Behavior on scale { NumberAnimation { duration: 120 } }
        }

        // Кнопка Play/Pause
        Rectangle {
            width: Theme.itemSizeExtraLarge
            height: Theme.itemSizeExtraLarge
            radius: width / 2
            color: Theme.highlightColor
            scale: playMouse.pressed ? 0.92 : 1.0
            Behavior on scale { NumberAnimation { duration: 120 } }

            Icon {
                anchors.centerIn: parent
                source: player.isPlaying
                        ? "image://theme/icon-m-pause"
                        : "image://theme/icon-m-play"
                color: Theme.primaryColor
                width: Theme.iconSizeLarge
                height: Theme.iconSizeLarge
            }

            MouseArea {
                id: playMouse
                anchors.fill: parent
                onClicked: player.isPlaying ? player.pause() : player.play()
            }
        }

        // Кнопка Next
        IconButton {
            icon.source: "image://theme/icon-m-next"
            // ИСПРАВЛЕНО: используем icon.width/height
            icon.width: Theme.iconSizeLarge
            icon.height: Theme.iconSizeLarge
            width: Theme.itemSizeLarge
            height: Theme.itemSizeLarge
            onClicked: player.playNext()

            scale: pressed ? 0.9 : 1.0
            Behavior on scale { NumberAnimation { duration: 120 } }
        }

        // Кнопка Repeat
        IconButton {
            icon.source: player.repeat
                         ? "image://theme/icon-m-repeat-on"
                         : "image://theme/icon-m-repeat"
            icon.color: player.repeat ? Theme.highlightColor : Theme.secondaryColor
            width: Theme.itemSizeMedium
            height: Theme.itemSizeMedium
            onClicked: player.repeat = !player.repeat
        }
    }
}
