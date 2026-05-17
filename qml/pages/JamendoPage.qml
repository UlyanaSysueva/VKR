import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: jamendoPage
    allowedOrientations: Orientation.All

    // --- ПАЛИТРА (Концепт "Медный матовый") ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#8E7A6D"
    readonly property color c_divider: "#2E231D"

    property var currentTrackId: player ? (player.currentTrackId || "") : ""
    property string apiError: ""
    property string downloadStatus: ""
    property int initialLimit: 20
    property int loadMoreLimit: 15
    property int nextOffset: 0
    property int lastRequestedLimit: 0
    property string currentQuery: ""
    property bool hasMore: true
    property bool loadingMore: false

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: jamendoPage.c_bgTop }
            GradientStop { position: 1.0; color: jamendoPage.c_bgBottom }
        }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        clip: true
        spacing: 12 // Чуть плотнее для стиля
        model: jamendoTracksModel

        header: Item {
            width: listView.width
            height: 220

            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                Label {
                    text: qsTr("Jamendo")
                    font.pixelSize: 42
                    font.bold: true
                    color: jamendoPage.c_textPrimary
                }

                // КРАСИВОЕ ПОЛЕ ПОИСКА
                Rectangle {
                    id: searchContainer
                    width: parent.width
                    height: 80
                    radius: 20
                    color: jamendoPage.c_surface
                    border.width: 1
                    border.color: searchField.activeFocus ? jamendoPage.c_accent : jamendoPage.c_divider

                    TextField {
                        id: searchField
                        width: parent.width
                        height: 70
                        anchors.centerIn: parent
                        textLeftMargin: 30
                        textRightMargin: 30
                        placeholderText: qsTr("Поиск музыки...")
                        color: jamendoPage.c_textPrimary
                        placeholderColor: jamendoPage.c_textSecondary
                        font.pixelSize: Theme.fontSizeMedium
                        Component.onCompleted: {
                            if (textEditor) {
                                textEditor.verticalAlignment = Text.AlignVCenter
                            }
                        }
                        background: null
                        labelVisible: false

                        onTextChanged: {
                            var trimmedText = text.trim()
                            if (trimmedText === currentQuery) return
                            searchDebounceTimer.pendingQuery = trimmedText
                            searchDebounceTimer.restart()
                        }
                    }
                    Timer {
                        id: searchDebounceTimer
                        interval: 500 // Ждем 500 мс после окончания ввода
                        repeat: false
                        property string pendingQuery: ""
                        onTriggered: {
                            jamendoApi.reset()
                            jamendoTracksModel.clear()
                            nextOffset = 0
                            hasMore = true
                            currentQuery = pendingQuery

                            if (currentQuery.length > 2) {
                                lastRequestedLimit = initialLimit
                                jamendoApi.searchTracksOffset(currentQuery, 0, initialLimit)
                            } else if (currentQuery.length === 0) {
                                lastRequestedLimit = initialLimit
                                jamendoApi.getTracksOffset(0, initialLimit)
                            }
                        }
                    }
                }
            }
        }

        delegate: ListItem {
                    id: trackCard
                    contentHeight: 110
                    width: listView.width

                    // Контекстное меню теперь привязано правильно
                    menu: ContextMenu {
                        MenuItem {
                            text: qsTr("Информация")
                            onClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": model })
                        }
                        MenuItem {
                            text: qsTr("Похожие треки")
                            onClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": model })
                        }
                        MenuItem {
                            text: qsTr("Добавить в плейлист")
                            onClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": model })
                        }
                    }

                    Rectangle {
                        id: cardContent
                        width: parent.width - 40
                        height: 100
                        radius: 24
                        anchors.centerIn: parent
                        color: trackCard.highlighted ? "#251D18" : jamendoPage.c_surface

                        border.width: 1
                        border.color: model.trackId === currentTrackId ? jamendoPage.c_accent : "#15FFFFFF"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            spacing: 20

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
                                    color: model.trackId === currentTrackId ? jamendoPage.c_accent : jamendoPage.c_textPrimary
                                    width: parent.width
                                    elide: Text.ElideRight
                                }

                                Label {
                                    text: model.artist
                                    font.pixelSize: 18
                                    color: jamendoPage.c_textSecondary
                                    width: parent.width
                                    elide: Text.ElideRight
                                }
                            }

                            IconButton {
                                id: downloadBtn
                                anchors.verticalCenter: parent.verticalCenter
                                // Проверка через свойство модели или downloader
                                property bool isDownloaded: fileDownloader.isDownloaded(model.trackId)
                                icon.source: isDownloaded ? "image://theme/icon-m-acknowledge" : "image://theme/icon-m-download"
                                icon.palette.primaryColor: isDownloaded ? jamendoPage.c_accent : jamendoPage.c_textSecondary
                                enabled: !isDownloaded
                                onClicked: {
                                    fileDownloader.downloadTrack(model.url, model.trackId, model.artist, model.title, model.coverUrl)
                                }
                            }
                        }
                    }

                    onClicked: {
                        if (player.currentTrackId === model.trackId && player.isPlaying) {
                            player.pause()
                        } else {
                            player.playTrackAt(index)
                        }
                    }
                }
        footer: Item {
            width: listView.width
            height: loadingMore ? Theme.itemSizeLarge : 140 // Чтобы нижний бар не перекрывал список
            BusyIndicator { anchors.centerIn: parent; running: loadingMore; size: BusyIndicatorSize.Small }
        }

        VerticalScrollDecorator {}

        onContentYChanged: {
            if (loadingMore || !hasMore || jamendoApi.loading || jamendoTracksModel.count === 0) return
            if (contentHeight - (contentY + height) < 600) loadMore()
        }
    }

    ListModel { id: jamendoTracksModel }

    // ЛОГИКА API (Без изменений, только фикс индикатора)
    Connections {
        target: jamendoApi
        onTracksReceived: {
            loadingMore = false
            for (var i = 0; i < tracks.length; i++) {
                if (!trackExists(tracks[i].trackId)) jamendoTracksModel.append(tracks[i])
            }
            nextOffset += lastRequestedLimit
            if (tracks.length < lastRequestedLimit) hasMore = false
        }
    }

    function trackExists(trackId) {
        for (var i = 0; i < jamendoTracksModel.count; i++) {
            if (jamendoTracksModel.get(i).trackId === trackId) return true
        }
        return false
    }

    function loadMore() {
        if (loadingMore || !hasMore || jamendoApi.loading) return
        loadingMore = true
        lastRequestedLimit = loadMoreLimit
        if (currentQuery.length > 0) jamendoApi.searchTracksOffset(currentQuery, nextOffset, loadMoreLimit)
        else jamendoApi.getTracksOffset(nextOffset, loadMoreLimit)
    }

    Component.onCompleted: {
        jamendoApi.reset()
        jamendoTracksModel.clear()
        jamendoApi.getTracksOffset(0, initialLimit)
    }

    BottomPlayerBar { id: bottomBar; anchors.bottom: parent.bottom }
    // --- СИСТЕМА УВЕДОМЛЕНИЙ В НАШЕМ СТИЛЕ ---

        property string toastMessage: ""

        Connections {
            onDownloadFinished: {
                toastMessage = qsTr("Трек успешно сохранен")
                toastTimer.restart()
            }
            onDownloadError: {
                toastMessage = qsTr("Ошибка при загрузке")
                toastTimer.restart()
            }
        }

        // Всплывающее уведомление (Toast)
        Rectangle {
            id: toastPopup
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: bottomBar.top
            anchors.bottomMargin: 20

            width: toastLabel.width + 60
            height: 70
            radius: 35

            // Матовый темный фон с медной обводкой
            color: "#E61A1411" // Немного прозрачности
            border.color: jamendoPage.c_accent
            border.width: 1

            opacity: toastMessage !== "" ? 1.0 : 0.0
            scale: toastMessage !== "" ? 1.0 : 0.8
            visible: opacity > 0

            Behavior on opacity { FadeAnimation {} }
            Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

            Row {
                anchors.centerIn: parent
                spacing: 15

                // Иконка статуса (можно менять в зависимости от текста, если нужно)
                Icon {
                    source: "image://theme/icon-s-cloud-download"
                    color: jamendoPage.c_accent
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    id: toastLabel
                    text: toastMessage
                    color: jamendoPage.c_textPrimary
                    font.pixelSize: Theme.fontSizeSmall
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Timer {
            id: toastTimer
            interval: 3000
            onTriggered: toastMessage = ""
        }

        // Индикатор первичной загрузки (BusyIndicator) в центре
        BusyIndicator {
            anchors.centerIn: parent
            running: jamendoApi.loading && jamendoTracksModel.count === 0
            size: BusyIndicatorSize.Large
            // В Sailfish нельзя напрямую менять цвет BusyIndicator,
            // но мы можем наложить легкий цветной фильтр через палитру
            palette.highlightColor: jamendoPage.c_accent
        }
}
