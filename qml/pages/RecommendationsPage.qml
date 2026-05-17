import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: recommendationsPage
    allowedOrientations: Orientation.All

    // --- ПАЛИТРА (Концепт "Медный матовый") ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#8E7A6D"
    readonly property color c_divider: "#2E231D"

    property var currentTrack: null
    property string currentTrackId: player ? (player.currentTrackId || "") : ""
    property string toastMessage: ""

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: recommendationsPage.c_bgTop }
            GradientStop { position: 1.0; color: recommendationsPage.c_bgBottom }
        }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        clip: true
        spacing: 12
        model: recommendationsModel

        header: Item {
            width: listView.width
            height: 20

            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 12

                Label {
                    text: qsTr("Рекомендации")
                    font.pixelSize: 42
                    font.bold: true
                    color: recommendationsPage.c_textPrimary
                }

                Label {
                    text: currentTrack ? qsTr("Похоже на: %1 — %2").arg(currentTrack.artist || "?").arg(currentTrack.title || "?")
                                       : qsTr("Воспроизведите трек для рекомендаций")
                    font.pixelSize: 18
                    color: recommendationsPage.c_accent
                    wrapMode: Text.Wrap
                    width: parent.width
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: recommendationsPage.c_divider
                    opacity: 0.6
                }
            }
        }

        // КАСТОМНАЯ ЗАГЛУШКА В НАШЕМ СТИЛЕ
        Column {
            anchors.centerIn: parent
            width: parent.width - 100
            spacing: 20
            visible: recommendationsModel.count === 0 && !busyIndicator.running

            Icon {
                source: "image://theme/icon-l-music"
                width: 120; height: 120
                anchors.horizontalCenter: parent.horizontalCenter
                color: recommendationsPage.c_accent
                opacity: 0.4
            }

            Label {
                text: qsTr("Эфир пуст")
                font.pixelSize: 32; font.bold: true
                color: recommendationsPage.c_textPrimary
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Label {
                text: qsTr("Запустите трек, и мы найдём для вас похожие мелодии")
                font.pixelSize: 20
                color: recommendationsPage.c_textSecondary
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
                color: trackCard.highlighted ? "#251D18" : recommendationsPage.c_surface

                border.width: 1
                border.color: model.trackId === currentTrackId ? recommendationsPage.c_accent : "#15FFFFFF"

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 20

                    // Фикс обложки (через Rectangle + clip)
                    Rectangle {
                        width: 70; height: 70
                        radius: 14
                        color: "#120D0A"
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
                            color: model.trackId === currentTrackId ? recommendationsPage.c_accent : recommendationsPage.c_textPrimary
                            width: parent.width
                            elide: Text.ElideRight
                        }

                        Label {
                            text: model.artist
                            font.pixelSize: 18
                            color: recommendationsPage.c_textSecondary
                            width: parent.width
                            elide: Text.ElideRight
                        }
                    }

                    IconButton {
                        id: downloadBtn
                        anchors.verticalCenter: parent.verticalCenter
                        property bool isDownloaded: fileDownloader.isDownloaded(model.trackId)
                        icon.source: isDownloaded ? "image://theme/icon-m-acknowledge" : "image://theme/icon-m-download"
                        icon.palette.primaryColor: isDownloaded ? recommendationsPage.c_accent : recommendationsPage.c_textSecondary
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

        VerticalScrollDecorator {}
    }

    ListModel { id: recommendationsModel }

    // ИНДИКАТОР В НАШЕМ ЦВЕТЕ
    BusyIndicator {
        id: busyIndicator
        anchors.centerIn: parent
        running: false
        size: BusyIndicatorSize.Large
        palette.highlightColor: recommendationsPage.c_accent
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

    // --- УВЕДОМЛЕНИЯ ---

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
        color: "#F21A1411"; border.color: recommendationsPage.c_accent; border.width: 1
        opacity: toastMessage !== "" ? 1.0 : 0.0
        visible: opacity > 0
        Behavior on opacity { FadeAnimation {} }
        Row {
            anchors.centerIn: parent; spacing: 20
            Icon { source: "image://theme/icon-s-cloud-download"; color: recommendationsPage.c_accent }
            Label { id: toastLabel; text: toastMessage; color: recommendationsPage.c_textPrimary; font.pixelSize: Theme.fontSizeSmall }
        }
    }

    Timer { id: toastTimer; interval: 3000; onTriggered: toastMessage = "" }
    Timer { id: debounceTimer; interval: 800; repeat: false; onTriggered: performActualReload() }

    BottomPlayerBar { id: bottomBar; anchors.bottom: parent.bottom }
}
