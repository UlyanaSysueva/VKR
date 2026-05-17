import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: coverRoot

    // Ссылка на глобальную тему приложения
    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    // Глубокий градиентный фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: coverRoot.c_bgTop }
            GradientStop { position: 1.0; color: coverRoot.c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 500 } }
    }

    // Мягкое виньетирование для глубины (адаптивная прозрачность)
    Rectangle {
        anchors.fill: parent
        opacity: isDark ? 0.3 : 0.15
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: isDark ? "black" : "#40000000" }
        }
    }

    // Основной контент
    Column {
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingLarge
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.paddingMedium
        anchors.rightMargin: Theme.paddingMedium
        spacing: 6

        Label {
            width: parent.width
            text: player && player.currentTitle ? player.currentTitle : qsTr("Нет трека")
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
            color: c_textPrimary
            truncationMode: TruncationMode.Fade
            horizontalAlignment: Text.AlignHCenter
        }

        Label {
            width: parent.width
            text: player && player.currentArtist ? player.currentArtist : ""
            font.pixelSize: Theme.fontSizeTiny
            color: c_accent
            truncationMode: TruncationMode.Fade
            horizontalAlignment: Text.AlignHCenter
            opacity: text !== "" ? 1.0 : 0.0
            Behavior on opacity { FadeAnimation {} }
        }
    }

    // Рамка для обложки в стиле карточки
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.6
        height: width
        radius: 15
        color: isDark ? "#1A1411" : "#F5E9DE"
        clip: true

        // Тонкая рамка
        border.color: isDark ? Qt.rgba(165/255, 106/255, 58/255, 0.2) : Qt.rgba(0, 0, 0, 0.1)
        border.width: 1

        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            smooth: true
            opacity: status === Image.Ready ? 1.0 : 0.3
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

            Behavior on opacity { FadeAnimation {} }
        }
    }

    // Кнопки управления (CoverActionList)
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
            iconSource: "image://theme/icon-m-enter-accept"
            onTriggered: {
                __window.activate()
            }
        }
    }
}
