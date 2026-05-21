import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: filterPage
    allowedOrientations: Orientation.All

    // --- ВХОДНЫЕ ПАРАМЕТРЫ ИЗ HOMETAB ---
    property string filterType: ""   // "tags" или "location_country"
    property string filterValue: ""  // например, "rock" или "ITA"
    property string title: ""        // Заголовок выборки ("Рок", "Италия")

    // Стилизация (подтягивается из глобального appWindow)
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property bool isDark: appWindow.isDark
    readonly property color c_divider: isDark ? "#2E231D" : "#E8D8CA"

    // Синхронизация системных цветов (убираем синеву Silica, как на JamendoPage)
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_cardTop : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    // Для отслеживания текущего трека в плеере
    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // Фоновый градиент страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    // Мягкое атмосферное свечение сверху
    Rectangle {
        width: parent.width * 1.2; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        radius: width / 2
        color: c_accent
        opacity: isDark ? 0.08 : 0.12
        smooth: true
    }

    // Логика подписки на сигналы бэкенда JamendoApi
    Connections {
        target: jamendoApi

        onTracksReceived: {
            if (filterPage.status === PageStatus.Active || filterPage.status === PageStatus.Activating) {
                tracksModel.clear()
                for (var i = 0; i < tracks.length; i++) {
                    tracksModel.append(tracks[i])
                }
            }
        }

        onErrorOccurred: {
            if (filterPage.status === PageStatus.Active) {
                console.log("Error from JamendoApi: " + message)
            }
        }
    }

    Component.onCompleted: {
        tracksModel.clear()
        jamendoApi.getTracksByFilter(filterPage.filterType, filterPage.filterValue, 0, 30)
    }

    // --- ИНТЕРФЕЙСНАЯ ЧАСТЬ ---
    SilicaListView {
        id: listView
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top   // Привязка к верхней границе плеера
        clip: true
        spacing: 12

        model: ListModel { id: tracksModel }

        header: PageHeader {
            title: filterPage.title
            description: tracksModel.count > 0 ? qsTr("Доступно треков: ") + tracksModel.count : ""
        }

        delegate: TrackDelegate {
            id: trackDelegateItem
            width: listView.width

            showDownloadButton: true

            // Формируем структуру объекта track, идентичную JamendoPage
            track: {
                "trackId": model.trackId || "",
                "title": model.title || "Unknown",
                "artist": model.artist || "Unknown",
                "album": model.album || "",
                "url": model.url || "",
                "coverUrl": model.coverUrl || "",
                "duration": model.duration || 0,
                "source": "jamendo"
            }

            // Связываем состояние анимации и иконки с плеером
            isPlaying: track &&
                       currentTrackId === track.trackId &&
                       player.isPlaying

            onClicked: playThisTrack(index)

            onPlayClicked: {
                if (player.currentTrackId === track.trackId && player.isPlaying) {
                    player.pause()
                } else {
                    playThisTrack(index)
                }
            }

            onDownloadClicked: {
                fileDownloader.downloadTrack(track.url, track.trackId, track.artist, track.title, track.coverUrl)
            }

            // Контекстное меню
            onAddToPlaylistClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            onInfoClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            onRecommendationsClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            onDeleteClicked: console.log("Удаление треков из Jamendo не поддерживается напрямую")
        }

        // Отступ снизу, чтобы последний элемент не уходил под плеер слишком плотно
        footer: Item {
            width: listView.width
            height: 40
        }

        VerticalScrollDecorator { color: c_accent }
    }

    // Функция воспроизведения и инициализации очереди плеера
    function playThisTrack(targetIndex) {
        var queue = []
        for (var i = 0; i < tracksModel.count; i++) {
            var item = tracksModel.get(i)
            queue.push({
                "trackId": item.trackId,
                "title": item.title,
                "artist": item.artist,
                "album": item.album || "",
                "url": item.url,
                "coverUrl": item.coverUrl || "",
                "duration": item.duration || 0,
                "source": "jamendo"
            })
        }
        player.setQueue(queue)
        player.playTrackAt(targetIndex)
    }

    // Индикатор первичной загрузки (отображается по центру, пока модель пуста)
    BusyIndicator {
        anchors.centerIn: parent
        running: jamendoApi.loading && tracksModel.count === 0
        size: BusyIndicatorSize.Large
        palette.highlightColor: c_accent
    }

    // Сообщение, если список оказался пуст
    Label {
        anchors.centerIn: parent
        text: qsTr("Ничего не найдено")
        color: c_textSecondary
        visible: !jamendoApi.loading && tracksModel.count === 0
        font.pixelSize: Theme.fontSizeMedium
    }

    // Панель нижнего плеера
    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        width: parent.width
        z: 10
    }
}
