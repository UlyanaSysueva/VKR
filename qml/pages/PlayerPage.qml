import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: playerPage
    allowedOrientations: Orientation.All

    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_cardInner: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accentLight: appWindow.c_accentSoft
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    palette {
        highlightColor: c_accent
        primaryColor: c_textPrimary
    }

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

    // ОСНОВНОЙ ФОН СТРАНИЦЫ
    Rectangle {
        id: mainBackground
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Диммер (только затемнение)
    Rectangle {
        id: menuDimmer
        anchors.fill: parent
        color: "black"
        opacity: menuOpen ? (isDark ? 0.6 : 0.3) : 0.0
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

                // Мягкое внешнее свечение
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 1.2; height: width
                    radius: width / 2
                    color: c_accent
                    opacity: isDark ? 0.12 : 0.2
                    smooth: true
                }

                // Рамка обложки с градиентом как у кнопки Play
                Rectangle {
                    anchors.fill: parent
                    radius: 40
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: c_accentLight }
                        GradientStop { position: 1.0; color: c_accent }
                    }
                    border.width: 1
                    border.color: isDark ? "#40FFFFFF" : "#20000000"
                    clip: true

                    Image {
                        anchors.fill: parent
                        anchors.margins: 6 // Немного увеличил отступ, чтобы был виден "медный" контур
                        source: player.currentCoverUrl ? player.currentCoverUrl : "image://theme/icon-l-music"
                        fillMode: Image.PreserveAspectCrop
                        // Если обложки нет, иконка будет на медном фоне
                    }
                }
            }

            // ИНФО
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
                        icon.color: isSaved ? c_accent : c_textPrimary
                        onClicked: isSaved ? playlistManager.removeSavedTrack(player.currentTrackId) : playlistManager.saveTrack(playerPage.track)
                    }

                    IconButton {
                        icon.source: "image://theme/icon-m-more"
                        icon.color: menuOpen ? c_accent : c_textPrimary
                        onClicked: menuOpen = !menuOpen
                    }
                }
            }

            // ПРОГРЕСС
            Item {
                width: parent.width - 40
                height: 80
                anchors.horizontalCenter: parent.horizontalCenter

                Label {
                    id: currentTimeLabel
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    text: formatTime(player.position)
                    font.pixelSize: Theme.fontSizeTiny; color: c_textSecondary; width: 80; horizontalAlignment: Text.AlignRight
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
                                color: (index / barRow.barCount < playerPage.progressAnim) ? c_accent : (isDark ? "#15FFFFFF" : "#15000000")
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

            // УПРАВЛЕНИЕ
            Item {
                width: parent.width; height: 160
                Row {
                    anchors.centerIn: parent; spacing: 40

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: player.shuffle ? "image://theme/icon-m-shuffle" : "image://theme/icon-m-transfer"
                        icon.color: player.shuffle ? c_accent : c_textSecondary
                        onClicked: player.shuffle = !player.shuffle
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-previous"
                        icon.color: c_textPrimary; onClicked: player.playPrevious()
                    }

                    Rectangle {
                        id: playButton
                        width: 120; height: 120; radius: 60; anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: c_accentLight }
                            GradientStop { position: 1.0; color: c_accent }
                        }
                        Icon {
                            anchors.centerIn: parent; width: 54; height: 54
                            source: player.isPlaying ? "image://theme/icon-m-pause" : "image://theme/icon-m-play"
                            color: "white"
                        }
                        MouseArea { anchors.fill: parent; onClicked: player.isPlaying ? player.pause() : player.play() }
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-next"
                        icon.color: c_textPrimary; onClicked: player.playNext()
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: isCurrentTrackDownloaded ? "image://theme/icon-m-acknowledge" : "image://theme/icon-m-download"
                        icon.color: isCurrentTrackDownloaded ? c_accent : c_textPrimary
                        enabled: player.currentSource === "jamendo" && !isCurrentTrackDownloaded
                        onClicked: fileDownloader.downloadTrack(player.currentUrl, player.currentTrackId, player.currentArtist, player.currentTitle, player.currentCoverUrl)
                    }
                }
            }
        }
    }

    // --- КОНТЕКСТНОЕ МЕНЮ С ФОНОМ СТРАНИЦЫ ---
    Rectangle {
        id: customMenu
        width: parent.width
        height: menuColumn.height + 60
        y: menuOpen ? parent.height - height : parent.height
        anchors.horizontalCenter: parent.horizontalCenter
        z: 20
        radius: 40
        clip: true

        // ФОН МЕНЮ (Копирует градиент страницы)
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: c_bgTop }
                GradientStop { position: 1.0; color: c_bgBottom }
            }
        }

        // Обрезка нижних углов
        Rectangle {
            width: parent.width; height: 40
            color: c_bgBottom
            anchors.bottom: parent.bottom
        }

        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Column {
            id: menuColumn
            width: parent.width
            anchors.top: parent.top
            anchors.topMargin: 10

            Item {
                width: parent.width; height: 40
                Rectangle {
                    width: 60; height: 5; radius: 2.5
                    color: isDark ? "#30FFFFFF" : "#15000000"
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
                    Label {
                        anchors.left: parent.left; anchors.leftMargin: 40
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: parent.highlighted ? c_accent : c_textPrimary
                        font.pixelSize: Theme.fontSizeMedium
                    }
                    onClicked: {
                        playerPage.menuOpen = false
                        if (modelData.action === "info") pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": playerPage.track })
                        if (modelData.action === "lyrics") pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": playerPage.track })
                        if (modelData.action === "rec") pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": playerPage.track })
                        if (modelData.action === "add") pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": playerPage.track })
                    }
                }
            }
            Item { width: parent.width; height: Theme.paddingLarge }
        }
    }
}
