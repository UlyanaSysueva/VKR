import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: jamendoPage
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

    // Синхронизация системных цветов (убираем синеву Silica)
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_surface : "#FFFFFF"
        primaryColor: c_textPrimary
    }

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

    // Основной фон страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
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

    SilicaListView {
        id: listView
        anchors.fill: parent
        clip: true
        spacing: 12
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
                    color: c_textPrimary
                }

                // КРАСИВОЕ ПОЛЕ ПОИСКА (Адаптивное)
                Rectangle {
                    id: searchContainer
                    width: parent.width
                    height: 80
                    radius: 20
                    color: isDark ? c_surface : "#F5E9DE"
                    border.width: 1
                    border.color: searchField.activeFocus ? c_accent : c_divider

                    // Тень для поиска в светлой теме
                    layer.enabled: !isDark
                    layer.effect: Qt.createQmlObject("import QtGraphicalEffects 1.0; DropShadow { blur: 15; color: '#10000000'; verticalOffset: 4 }", parent)

                    TextField {
                        id: searchField
                        width: parent.width
                        height: 70
                        anchors.centerIn: parent
                        textLeftMargin: 30
                        textRightMargin: 30
                        placeholderText: qsTr("Поиск музыки...")
                        color: c_textPrimary
                        placeholderColor: c_textSecondary
                        font.pixelSize: Theme.fontSizeMedium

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
                        interval: 500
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
            highlightedColor: "transparent"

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
            height: loadingMore ? Theme.itemSizeLarge : 140
            BusyIndicator {
                anchors.centerIn: parent
                running: loadingMore
                size: BusyIndicatorSize.Small
                palette.highlightColor: c_accent
            }
        }

        VerticalScrollDecorator { color: c_accent }

        onContentYChanged: {
            if (loadingMore || !hasMore || jamendoApi.loading || jamendoTracksModel.count === 0) return
            if (contentHeight - (contentY + height) < 600) loadMore()
        }
    }

    ListModel { id: jamendoTracksModel }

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

    BottomPlayerBar { id: bottomBar; anchors.bottom: parent.bottom; z: 10 }

    /* ==========
       СИСТЕМА УВЕДОМЛЕНИЙ (Toast)
       ==========
    */
    property string toastMessage: ""

    Connections {
        target: fileDownloader
        onDownloadFinished: {
            toastMessage = qsTr("Трек успешно сохранен")
            toastTimer.restart()
        }
        onDownloadError: {
            toastMessage = qsTr("Ошибка при загрузке")
            toastTimer.restart()
        }
    }

    Rectangle {
        id: toastPopup
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: 20

        width: toastLabel.width + 80
        height: 75
        radius: 37.5

        // Адаптивный фон уведомления
        color: isDark ? Qt.rgba(26/255, 20/255, 17/255, 0.95) : Qt.rgba(245/255, 233/255, 222/255, 0.95)
        border.color: c_accent
        border.width: 1

        opacity: toastMessage !== "" ? 1.0 : 0.0
        scale: toastMessage !== "" ? 1.0 : 0.8
        visible: opacity > 0

        Behavior on opacity { FadeAnimation {} }
        Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }

        Row {
            anchors.centerIn: parent
            spacing: 15

            Icon {
                source: "image://theme/icon-s-cloud-download"
                color: c_accent
                anchors.verticalCenter: parent.verticalCenter
            }

            Label {
                id: toastLabel
                text: toastMessage
                color: c_textPrimary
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

    // Индикатор первичной загрузки
    BusyIndicator {
        anchors.centerIn: parent
        running: jamendoApi.loading && jamendoTracksModel.count === 0
        size: BusyIndicatorSize.Large
        palette.highlightColor: c_accent
    }
}
