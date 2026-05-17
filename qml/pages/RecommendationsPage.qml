import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: recommendationsPage
    allowedOrientations: Orientation.All

    // Ссылка на глобальную тему
    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_surface: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_divider: isDark ? "#2E231D" : "#E8D8CA"

    // Синхронизация системной палитры (прощай, синева!)
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_surface : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    property var currentTrack: null
    property string currentTrackId: player ? (player.currentTrackId || "") : ""
    property string toastMessage: ""

    // Основной фон страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Атмосферное свечение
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

    SilicaListView {
        id: listView
        anchors.fill: parent
        clip: true
        spacing: 12
        model: recommendationsModel

        header: Item {
            width: listView.width
            height: 200 // Увеличили высоту для заголовка

            Column {
                anchors.fill: parent
                anchors.margins: 24
                anchors.topMargin: 54
                spacing: 12

                Label {
                    text: qsTr("Рекомендации")
                    font.pixelSize: 42
                    font.bold: true
                    color: c_textPrimary
                }

                Label {
                    text: currentTrack ? qsTr("Похоже на: %1 — %2").arg(currentTrack.artist || "?").arg(currentTrack.title || "?")
                                       : qsTr("Воспроизведите трек для рекомендаций")
                    font.pixelSize: 18
                    color: c_accent
                    wrapMode: Text.Wrap
                    width: parent.width
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: c_divider
                    opacity: 0.6
                }
            }
        }

        // КАСТОМНАЯ ЗАГЛУШКА (Адаптивная)
        Column {
            anchors.centerIn: parent
            width: parent.width - 100
            spacing: 20
            visible: recommendationsModel.count === 0 && !busyIndicator.running

            Icon {
                source: "image://theme/icon-l-music"
                width: 120; height: 120
                anchors.horizontalCenter: parent.horizontalCenter
                color: c_accent
                opacity: 0.4
            }

            Label {
                text: qsTr("Эфир пуст")
                font.pixelSize: 32; font.bold: true
                color: c_textPrimary
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Label {
                text: qsTr("Запустите трек, и мы найдём для вас похожие мелодии")
                font.pixelSize: 20
                color: c_textSecondary
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                width: parent.width
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        delegate: ListItem {
            id: trackCard
            contentHeight: 110
            width: listView.width
            highlightedColor: "transparent"

            menu: ContextMenu {
                MenuItem { text: qsTr("Информация"); onClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": model }) }
                MenuItem { text: qsTr("Текст песни"); onClicked: pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": model }) }
                MenuItem { text: qsTr("Добавить в плейлист"); onClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": model }) }
            }

            Rectangle {
                id: cardContent
                width: parent.width - 40
                height: 100
                radius: 24
                anchors.centerIn: parent

                // Адаптивная заливка карточки
                color: {
                    if (trackCard.highlighted) return isDark ? "#251D18" : "#F5EADF"
                    return isDark ? c_surface : "#FFFFFF"
                }

                border.width: 1
                border.color: model.trackId === currentTrackId ? c_accent : (isDark ? "#15FFFFFF" : "#10000000")

                // Тень для светлой темы
                layer.enabled: !isDark
                layer.effect: Qt.createQmlObject("import QtGraphicalEffects 1.0; DropShadow { blur: 15; color: '#08000000'; verticalOffset: 4 }", parent)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 20

                    Rectangle {
                        width: 70; height: 70
                        radius: 14
                        color: isDark ? "#0F0B09" : "#E5D5C8"
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        Image {
                            anchors.fill: parent
                            source: model.coverUrl ? model.coverUrl : "image://theme/icon-m-music"
                            fillMode: Image.PreserveAspectCrop
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 160
                        spacing: 4

                        Label {
                            text: model.title
                            font.pixelSize: 26
                            font.bold: model.trackId === currentTrackId
                            color: model.trackId === currentTrackId ? c_accent : c_textPrimary
                            width: parent.width
                            elide: Text.ElideRight
                        }

                        Label {
                            text: model.artist
                            font.pixelSize: 18
                            color: c_textSecondary
                            width: parent.width
                            elide: Text.ElideRight
                        }
                    }

                    IconButton {
                        id: downloadBtn
                        anchors.verticalCenter: parent.verticalCenter
                        property bool isDownloaded: fileDownloader.isDownloaded(model.trackId)
                        icon.source: isDownloaded ? "image://theme/icon-m-acknowledge" : "image://theme/icon-m-download"
                        icon.color: isDownloaded ? c_accent : c_textSecondary
                        enabled: !isDownloaded
                        onClicked: fileDownloader.downloadTrack(model.url, model.trackId, model.artist, model.title, model.coverUrl)
                    }
                }
            }

            onClicked: player.playTrackAt(index)
        }

        footer: Item {
            width: listView.width
            height: 140
        }

        VerticalScrollDecorator { color: c_accent }
    }

    ListModel { id: recommendationsModel }

    // ИНДИКАТОР В НАШЕМ ЦВЕТЕ
    BusyIndicator {
        id: busyIndicator
        anchors.centerIn: parent
        running: false
        size: BusyIndicatorSize.Large
        palette.highlightColor: c_accent
    }

    // --- ЛОГИКА ---

    onCurrentTrackChanged: if (currentTrack && currentTrack.trackId) reloadRecommendations()

    function reloadRecommendations() {
        if (busyIndicator.running || !currentTrack) return
        debounceTimer.restart()
    }

    function performActualReload() {
        if (recommendationsPage.status !== PageStatus.Active || !currentTrack) return
        recommendationsModel.clear()
        busyIndicator.running = true
        var targetGenre = currentTrack.genre || ""
        var targetTags = player.currentTags || ""
        recommendationManager.fetchRemoteRecommendations(targetGenre, targetTags)
    }

    Connections {
        target: recommendationManager
        onNetRecommendationsReady: {
            for (var i = 0; i < netTracks.length; i++) {
                var exists = false
                for (var j = 0; j < recommendationsModel.count; j++) {
                    if (recommendationsModel.get(j).trackId === netTracks[i].trackId) { exists = true; break }
                }
                if (!exists) recommendationsModel.append(netTracks[i])
            }
            busyIndicator.running = false
        }
    }

    Connections {
        target: player
        onCurrentTrackChanged: {
            if (recommendationsPage.status === PageStatus.Active && player.currentTrackId !== "") {
                currentTrack = { "trackId": player.currentTrackId, "artist": player.currentArtist, "title": player.currentTitle, "genre": player.currentGenre }
                reloadRecommendations()
            }
        }
    }

    // --- УВЕДОМЛЕНИЯ (Toast) ---

    Connections {
        target: fileDownloader
        onDownloadFinished: { toastMessage = qsTr("Сохранено"); toastTimer.restart() }
        onDownloadError: { toastMessage = qsTr("Ошибка загрузки"); toastTimer.restart() }
    }

    Rectangle {
        id: toastPopup
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: 20
        width: toastLabel.width + 100; height: 80; radius: 40

        // Адаптивный фон тоста
        color: isDark ? Qt.rgba(26/255, 20/255, 17/255, 0.95) : Qt.rgba(245/255, 233/255, 222/255, 0.95)
        border.color: c_accent
        border.width: 1

        opacity: toastMessage !== "" ? 1.0 : 0.0
        scale: toastMessage !== "" ? 1.0 : 0.8
        visible: opacity > 0

        Behavior on opacity { FadeAnimation {} }
        Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }

        Row {
            anchors.centerIn: parent; spacing: 20
            Icon { source: "image://theme/icon-s-cloud-download"; color: c_accent }
            Label {
                id: toastLabel
                text: toastMessage
                color: c_textPrimary
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    Timer { id: toastTimer; interval: 3000; onTriggered: toastMessage = "" }
    Timer { id: debounceTimer; interval: 800; repeat: false; onTriggered: performActualReload() }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
