import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: playerPage
    allowedOrientations: Orientation.All

    // --- ПАЛИТРА ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_cardInner: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_accentLight: "#C58B56"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#8E7A6D"

    // Состояние нашего кастомного меню
    property bool menuOpen: false

    property var track: player ? {
        "trackId": player.currentTrackId,
        "title": player.currentTitle,
        "artist": player.currentArtist,
        "coverUrl": player.currentCoverUrl,
        "url": player.currentUrl,
        "source": player.currentSource,
        "duration": player.duration
    } : null

    property real progressTarget: player && player.duration > 0 ? player.position / player.duration : 0
    property real progressAnim: 0
    property bool seeking: false
    property bool isCurrentTrackDownloaded: player ? fileDownloader.isDownloaded(player.currentTrackId) : false

    function formatTime(ms) {
        if (!ms || ms < 0) return "0:00"
        var sec = Math.floor(ms / 1000), min = Math.floor(sec / 60)
        sec = sec % 60
        return min + ":" + (sec < 10 ? "0" + sec : sec)
    }

    Behavior on progressAnim {
        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
    }

    onProgressTargetChanged: if (!seeking) progressAnim = progressTarget

    // ФОН
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    // --- ФИКС СИНЕВЫ: Кастомный слой затемнения для меню ---
    Rectangle {
        id: menuDimmer
        anchors.fill: parent
        color: "black"
        opacity: menuOpen ? 0.7 : 0.0
        z: 10
        visible: opacity > 0
        Behavior on opacity { FadeAnimation {} }
        MouseArea {
            anchors.fill: parent
            enabled: playerPage.menuOpen
            onClicked: playerPage.menuOpen = false
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height
        // Блокируем скролл, когда открыто меню
        interactive: !menuOpen

        Column {
            id: column
            width: parent.width
            spacing: 35

            Item { width: parent.width; height: 60 }

            // ОБЛОЖКА
            Item {
                width: parent.width - 100
                height: width
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 1.2; height: width
                    radius: width / 2
                    color: c_accent
                    opacity: 0.12
                    smooth: true
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 40
                    color: c_cardInner
                    border.width: 1
                    border.color: "#20FFFFFF"
                    clip: true
                    Image {
                        anchors.fill: parent
                        anchors.margins: 4
                        source: player.currentCoverUrl ? player.currentCoverUrl : "image://theme/icon-l-music"
                        fillMode: Image.PreserveAspectCrop
                    }
                }
            }

            // ИНФО + ИЗБРАННОЕ + МЕНЮ
            Item {
                width: parent.width - 80
                height: 120
                anchors.horizontalCenter: parent.horizontalCenter

                Column {
                    anchors.left: parent.left
                    anchors.right: upperActions.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.rightMargin: 10
                    spacing: 8
                    Label {
                        width: parent.width
                        text: player.currentTitle || qsTr("Нет трека")
                        font.pixelSize: 42; font.bold: true
                        color: c_textPrimary; truncationMode: TruncationMode.Fade
                    }
                    Label {
                        width: parent.width
                        text: player.currentArtist || qsTr("Неизвестен")
                        font.pixelSize: 24; color: c_accent
                    }
                }

                Row {
                    id: upperActions
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    IconButton {
                        property bool isSaved: player ? playlistManager.isTrackSaved(player.currentTrackId) : false
                        icon.source: isSaved ? "image://theme/icon-m-favorite-selected" : "image://theme/icon-m-favorite"
                        icon.palette.primaryColor: isSaved ? c_accent : c_textPrimary
                        onClicked: isSaved ? playlistManager.removeSavedTrack(player.currentTrackId) : playlistManager.saveTrack(playerPage.track)
                    }

                    IconButton {
                        icon.source: "image://theme/icon-m-more"
                        icon.palette.primaryColor: menuOpen ? c_accent : c_textPrimary
                        onClicked: menuOpen = !menuOpen
                    }
                }
            }

            // ПРОГРЕСС-БАР
            Item {
                width: parent.width - 40
                height: 80
                anchors.horizontalCenter: parent.horizontalCenter

                Label {
                    id: currentTimeLabel
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    text: formatTime(player.position)
                    font.pixelSize: Theme.fontSizeTiny; color: c_textSecondary
                    width: 80; horizontalAlignment: Text.AlignRight
                }

                Item {
                    id: progressWrapper
                    anchors.left: currentTimeLabel.right; anchors.right: totalTimeLabel.left
                    anchors.margins: 20; height: parent.height; anchors.verticalCenter: parent.verticalCenter
                    Row {
                        id: barRow; anchors.fill: parent; spacing: 4
                        readonly property int barCount: Math.floor(width / (5 + spacing))
                        Repeater {
                            model: barRow.barCount
                            Rectangle {
                                width: 5; radius: 2.5
                                height: 10 + ((Math.sin(index * 0.5) + 1) / 2) * 25
                                anchors.verticalCenter: parent.verticalCenter
                                color: (index / barRow.barCount < playerPage.progressAnim) ? c_accent : "#15FFFFFF"
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: player.seek((mouse.x / width) * player.duration)
                        onPressed: playerPage.seeking = true
                        onPositionChanged: if (pressed) playerPage.progressAnim = Math.max(0, Math.min(1, mouse.x / width))
                        onReleased: { player.seek(playerPage.progressAnim * player.duration); playerPage.seeking = false }
                    }
                }

                Label {
                    id: totalTimeLabel
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    text: formatTime(player.duration)
                    font.pixelSize: Theme.fontSizeTiny; color: c_textSecondary; width: 80
                }
            }

            // ПАНЕЛЬ УПРАВЛЕНИЯ
            Item {
                width: parent.width; height: 160
                Row {
                    anchors.centerIn: parent; spacing: 40

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: player.shuffle ? "image://theme/icon-m-shuffle" : "image://theme/icon-m-transfer"
                        icon.palette.primaryColor: player.shuffle ? c_accent : c_textSecondary
                        onClicked: player.shuffle = !player.shuffle
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-previous"
                        icon.palette.primaryColor: c_textPrimary; onClicked: player.playPrevious()
                    }

                    Rectangle {
                        width: 120; height: 120; radius: 60; anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: c_accentLight }
                            GradientStop { position: 1.0; color: c_accent }
                        }
                        Icon {
                            anchors.centerIn: parent; width: 54; height: 54
                            source: player.isPlaying ? "image://theme/icon-m-pause" : "image://theme/icon-m-play"
                            color: c_textPrimary
                        }
                        MouseArea { anchors.fill: parent; onClicked: player.isPlaying ? player.pause() : player.play() }
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-next"
                        icon.palette.primaryColor: c_textPrimary; onClicked: player.playNext()
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: isCurrentTrackDownloaded ? "image://theme/icon-m-acknowledge" : "image://theme/icon-m-download"
                        icon.palette.primaryColor: isCurrentTrackDownloaded ? c_accent : c_textPrimary
                        enabled: player.currentSource === "jamendo" && !isCurrentTrackDownloaded
                        onClicked: {
                            fileDownloader.downloadTrack(player.currentUrl, player.currentTrackId, player.currentArtist, player.currentTitle, player.currentCoverUrl)
                        }
                    }
                }
            }
        }
    }

    // --- КАСТОМНОЕ МЕНЮ (DARK ROAST STYLE) ---
    // --- КАСТОМНОЕ МЕНЮ (DARK ROAST STYLE) ---
    Rectangle {
        id: customMenu
        width: parent.width
        // Фиксируем высоту или вычисляем её
        height: menuColumn.height + 60

        // Позиционирование: если menuOpen - прижимаем к низу, иначе прячем под экран
        y: menuOpen ? parent.height - height : parent.height

        anchors.horizontalCenter: parent.horizontalCenter
        color: c_cardInner
        radius: 40
        z: 20

        // Убираем скругление снизу, чтобы меню плотно прилегало к краю экрана
        Rectangle {
            width: parent.width
            height: 40
            color: parent.color
            anchors.bottom: parent.bottom
        }

        // Плавная анимация выезда
        Behavior on y {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        Column {
            id: menuColumn
            width: parent.width
            anchors.top: parent.top
            anchors.topMargin: 10

            // Декоративная полоска "Pull-to-close"
            Item {
                width: parent.width
                height: 40
                Rectangle {
                    width: 60; height: 5; radius: 2.5
                    color: "#30FFFFFF"
                    anchors.centerIn: parent
                }
            }

            Repeater {
                model: [
                    { "label": qsTr("Информация"), "action": "info" },
                    { "label": qsTr("Текст песни"), "action": "lyrics" },
                    { "label": qsTr("Похожие треки"), "action": "rec" },
                    { "label": qsTr("Добавить в плейлист"), "action": "add" }
                ]
                delegate: BackgroundItem {
                    width: parent.width
                    height: 90
                    Row {
                        anchors.left: parent.left; anchors.leftMargin: 40
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 25
                        Label {
                            text: modelData.label
                            color: parent.parent.highlighted ? c_textPrimary : "#E8D8CA"
                            font.pixelSize: Theme.fontSizeMedium
                        }
                    }
                    onClicked: {
                        playerPage.menuOpen = false // Сначала закрываем
                        if (modelData.action === "info") pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": playerPage.track })
                        if (modelData.action === "lyrics") pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": playerPage.track })
                        if (modelData.action === "rec") pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": playerPage.track })
                        if (modelData.action === "add") pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": playerPage.track })
                    }
                }
            }

            // Нижний отступ, чтобы элементы не обрезались на экранах с закруглениями
            Item { width: parent.width; height: Theme.paddingLarge }
        }
    }
}
