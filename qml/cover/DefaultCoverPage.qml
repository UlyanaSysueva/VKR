import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: coverRoot

    // --- НАША КОФЕЙНАЯ ПАЛИТРА ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#120D0A"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F5E9DE"
    readonly property color c_textSecondary: "#BDAA99"

    // Глубокий градиентный фон (как на главных страницах)
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: coverRoot.c_bgTop }
            GradientStop { position: 1.0; color: coverRoot.c_bgBottom }
        }
    }

    // Мягкое виньетирование для глубины
    Rectangle {
        anchors.fill: parent
        opacity: 0.3
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: "black" }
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
            color: c_accent // Имя исполнителя выделяем акцентным цветом
            truncationMode: TruncationMode.Fade
            horizontalAlignment: Text.AlignHCenter
            opacity: text !== "" ? 1.0 : 0.0
        }
    }

    // Рамка для обложки в стиле карточки
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.7
        height: width
        radius: 12
        color: "#1A1411"
        clip: true

        // Свечение под обложкой
        layer.enabled: true
        border.color: Qt.rgba(165/255, 106/255, 58/255, 0.2)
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

    // Кнопки управления (CoverActionList использует системные иконки,
    // но они автоматически подкрасятся под палитру приложения в Aurora OS)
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
