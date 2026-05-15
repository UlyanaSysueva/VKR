import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: playerPage
    allowedOrientations: Orientation.All

    // Передаем сюда текущий трек для удобства доступа к свойствам
    property var track: player ? {
        "trackId": player.currentTrackId,
        "title": player.currentTitle,
        "artist": player.currentArtist,
        "coverUrl": player.currentCoverUrl,
        "url": player.currentUrl,
        "source": player.currentSource
    } : null

    // Свойства для волнообразного прогресс-бара (как в контроллере)
    property real progressTarget: player && player.duration > 0 ? player.position / player.duration : 0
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

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        PullDownMenu {
            MenuItem {
                text: qsTr("Похожие треки")
                onClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            }
            MenuItem {
                text: qsTr("Текст песни")
                onClicked: pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            }
            MenuItem {
                text: qsTr("Информация")
                onClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            }
        }

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Сейчас играет")
            }

            // Обложка трека
            Item {
                width: parent.width - Theme.paddingLarge * 2
                height: width
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.paddingLarge
                    color: Theme.rgba(Theme.highlightColor, 0.1)

                    Image {
                        id: bigCover
                        anchors.fill: parent
                        anchors.margins: Theme.paddingMedium
                        source: player.currentCoverUrl ? player.currentCoverUrl : "image://theme/icon-l-music"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }
            }

            // Инфо, Контекстное меню и Кнопки действий (избранное/скачать)
            Item {
                width: parent.width
                height: Theme.itemSizeLarge + Theme.paddingMedium

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.paddingLarge
                    anchors.right: actionButtons.left
                    anchors.rightMargin: Theme.paddingMedium
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        width: parent.width
                        text: player.currentTitle || qsTr("Нет трека")
                        font.pixelSize: Theme.fontSizeExtraLarge
                        color: Theme.primaryColor
                        truncationMode: TruncationMode.Fade
                        font.bold: true
                    }

                    Label {
                        width: parent.width
                        text: player.currentArtist || ""
                        font.pixelSize: Theme.fontSizeMedium
                        color: Theme.secondaryColor
                        truncationMode: TruncationMode.Fade
                    }
                }

                Row {
                    id: actionButtons
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.paddingLarge
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.paddingSmall

                    // Кнопка скачать
                    IconButton {
                        visible: player.currentSource === "jamendo" && !fileDownloader.isDownloaded(player.currentTrackId)
                        icon.source: "image://theme/icon-m-download"
                        onClicked: fileDownloader.downloadTrack(player.currentUrl, player.currentTrackId, player.currentArtist, player.currentTitle, player.currentCoverUrl)
                    }

                    // Кнопка Избранное
                    IconButton {
                        id: favBtn
                        property bool isSaved: playlistManager.isTrackSaved(player.currentTrackId)
                        icon.source: isSaved ? "image://theme/icon-m-favorite-selected" : "image://theme/icon-m-favorite"
                        icon.color: isSaved ? Theme.highlightColor : Theme.primaryColor
                        onClicked: {
                            if (isSaved) playlistManager.removeSavedTrack(player.currentTrackId)
                            else playlistManager.saveTrack(track)
                        }
                    }

                    // НОВОЕ: Кнопка вызова контекстного меню опций трека
                    IconButton {
                        icon.source: "image://theme/icon-m-context-menu"
                        onClicked: {
                            // Открываем диалог информации или пушим меню, дублируя функционал PullDownMenu
                            pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
                        }
                    }
                }
            }

            // НОВОЕ: Стилизованный волнообразный прогресс-бар из контроллера
            Item {
                id: progressContainer
                width: parent.width - Theme.paddingLarge * 2
                anchors.horizontalCenter: parent.horizontalCenter
                height: 50 // Сделаем чуть повыше для удобства клика на странице плеера

                // Сама визуальная волна
                Row {
                    id: barRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: 4
                    spacing: 3 // Чуть увеличили отступ для крупных экранов страницы

                    Repeater {
                        // Рассчитываем количество полос динамически под ширину экрана
                        model: Math.floor(barRow.width / 8)

                        Rectangle {
                            width: 5
                            radius: width / 2

                            property int totalCount: Math.floor(barRow.width / 8)
                            property real indexProgress: index / totalCount
                            property real wave: (Math.sin(index * 0.35) + 1) / 2
                            property real baseHeight: 12 + wave * 22 // Сделали волну выше и красивее для главного экрана
                            property real stepWidth: 1.0 / totalCount

                            height: baseHeight
                            anchors.verticalCenter: parent.verticalCenter

                            property int activeIndex: Math.floor(playerPage.progressAnim / stepWidth)
                            property bool isCurrent: index === activeIndex
                            property bool isPast: index < activeIndex
                            property real localFill: 0

                            onIsCurrentChanged: {
                                if (isCurrent) {
                                    localFill = (playerPage.progressAnim % stepWidth) / stepWidth
                                } else if (isPast) {
                                    localFill = 1
                                } else {
                                    localFill = 0
                                }
                            }

                            Behavior on localFill {
                                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                            }

                            color: Theme.highlightColor
                            opacity: isPast ? 0.95 : isCurrent ? (0.2 + localFill * 0.8) : 0.15

                            Behavior on opacity { NumberAnimation { duration: 120 } }
                        }
                    }
                }

                // Тайм-лейблы (текущее время слева, общая длительность справа под волной)
                Label {
                    id: currentTimeLabel
                    anchors.left: parent.left
                    anchors.top: barRow.bottom
                    anchors.topMargin: Theme.paddingSmall
                    text: formatTime(player ? player.position : 0)
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.primaryColor
                }

                Label {
                    id: totalTimeLabel
                    anchors.right: parent.right
                    anchors.top: barRow.bottom
                    anchors.topMargin: Theme.paddingSmall
                    text: formatTime(player ? player.duration : 0)
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.secondaryColor
                }

                // Логика перемотки кликом/перетаскиванием
                MouseArea {
                    anchors.fill: barRow

                    onPressed: {
                        playerPage.seeking = true
                    }
                    onPositionChanged: {
                        if (pressed && player && player.duration > 0) {
                            var pos = mouse.x / width * player.duration
                            playerPage.progressAnim = pos / player.duration
                        }
                    }
                    onReleased: {
                        if (player && player.duration > 0) {
                            var pos = mouse.x / width * player.duration
                            player.seek(pos)
                        }
                        playerPage.seeking = false
                    }
                    onClicked: {
                        if (player && player.duration > 0) {
                            var pos = mouse.x / width * player.duration
                            player.seek(pos)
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

            // Панель управления и Кнопка Очереди
            Item {
                width: parent.width
                height: Theme.itemSizeExtraLarge

                Row {
                    anchors.centerIn: parent
                    spacing: Theme.paddingLarge * 1.5

                    // НОВОЕ: Кнопка переключения режимов воспроизведения (Перемешать/Повтор) из контроллера
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        property int playbackMode: !player.shuffle && !player.repeat ? 0 : player.shuffle ? 1 : 2
                        icon.source: playbackMode === 0 ? "image://theme/icon-m-transfer" : playbackMode === 1 ? "image://theme/icon-m-shuffle" : "image://theme/icon-m-repeat"
                        icon.color: playbackMode !== 0 ? Theme.highlightColor : Theme.secondaryColor
                        onClicked: {
                            if (playbackMode === 0) {
                                player.shuffle = true
                                player.repeat = false
                            } else if (playbackMode === 1) {
                                player.shuffle = false
                                player.repeat = true
                            } else {
                                player.shuffle = false
                                player.repeat = false
                            }
                        }
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-previous"
                        icon.width: Theme.iconSizeLarge
                        icon.height: Theme.iconSizeLarge
                        onClicked: player.playPrevious()
                    }

                    // Центральная кнопка Play/Pause
                    Rectangle {
                        width: Theme.itemSizeLarge; height: Theme.itemSizeLarge
                        radius: width / 2
                        color: Theme.highlightColor
                        anchors.verticalCenter: parent.verticalCenter
                        Icon {
                            anchors.centerIn: parent
                            source: player.isPlaying ? "image://theme/icon-m-pause" : "image://theme/icon-m-play"
                            color: Theme.primaryColor
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: player.isPlaying ? player.pause() : player.play()
                        }
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-next"
                        icon.width: Theme.iconSizeLarge
                        icon.height: Theme.iconSizeLarge
                        onClicked: player.playNext()
                    }

                    // НОВОЕ: Кнопка открытия Очереди треков (Queue/Playlist)
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-cloud-download" // Можно заменить на "image://theme/icon-m-list" или системную иконку списков
                        icon.color: Theme.primaryColor
                        onClicked: {
                            // Пушим страницу текущей очереди воспроизведения
                            pageStack.push(Qt.resolvedUrl("QueuePage.qml"))
                        }
                    }
                }
            }
        }
    }
}
