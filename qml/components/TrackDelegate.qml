import QtQuick 2.0
import Sailfish.Silica 1.0

ListItem {
    id: trackDelegate
    width: ListView.view ? ListView.view.width : parent.width

    // Управление состоянием кастомного меню
    property bool menuOpen: false
    contentHeight: menuOpen ? 110 + customMenu.height : 110
    showMenuOnPressAndHold: false // Отключаем системный вызов меню

    // Анимация раскрытия меню
    Behavior on contentHeight { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }

    // --- ЛОГИЧЕСКИЕ СВОЙСТВА ---
    property var track: null
    property bool isPlaying: false
    property int rowId: track && track.rowId ? track.rowId : -1
    property string localCoverPath: ""
    property string trackId: track && track.trackId ? track.trackId : ""
    property bool isSaved: false
    property bool showDuration: true
    property bool showDownloadButton: false
    property bool isDownloaded: false
    property bool isDownloading: false
    property int downloadPercent: 0

    // --- ПАЛИТРА DARK ROAST ---
    readonly property color c_accent_orange: "#B97842"
    readonly property color c_text_gold: "#F6EADF"
    readonly property color c_text_muted: "#8E7A6D"
    readonly property color c_surface: "#1A1411"

    // --- СИГНАЛЫ ---
    signal playClicked(var track)
    signal addToPlaylistClicked(var track)
    signal infoClicked(var track)
    signal removeClicked(var track)
    signal deleteClicked(var track)
    signal downloadClicked(var track)
    signal lyricsClicked(var track)
    signal recommendationsClicked(var track)

    // --- ФУНКЦИИ ---
    function updateSavedState() {
        if (trackDelegate.trackId !== "") {
            isSaved = playlistManager.isTrackSaved(trackDelegate.trackId)
        }
        if (!isSaved && trackDelegate.track && trackDelegate.track.url) {
            isSaved = playlistManager.isTrackSavedByUrl(trackDelegate.track.url)
        }
    }

    function updateDownloadState() {
        if (trackId) {
            isDownloaded = fileDownloader.isDownloaded(trackId)
            if (isDownloaded) {
                localCoverPath = fileDownloader.localCoverUrl(trackId)
            }
        } else {
            isDownloaded = false
            localCoverPath = ""
        }
    }

    function formatDuration(ms) {
        if (ms <= 0) return ""
        var sec = Math.floor(ms / 1000), min = Math.floor(sec / 60)
        sec = sec % 60
        return min + ":" + (sec < 10 ? "0" + sec : sec)
    }

    // --- ВИЗУАЛЬНАЯ ЧАСТЬ ---

    // Основной контейнер для содержимого трека
    Item {
        id: trackContent
        width: parent.width
        height: 110

        Rectangle {
            id: highlightBackground
            anchors.fill: parent
            anchors.margins: Theme.paddingSmall
            radius: 20
            color: trackDelegate.highlighted ? Qt.rgba(255, 255, 255, 0.05) : "transparent"
            border.width: isPlaying ? 1.5 : 0
            border.color: c_accent_orange
        }

        Rectangle {
            id: coverWrapper
            width: 80; height: 80; radius: 16; clip: true
            anchors.left: parent.left; anchors.leftMargin: Theme.paddingLarge
            anchors.verticalCenter: parent.verticalCenter
            color: "#120E0C"

            Image {
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: localCoverPath !== "" ? localCoverPath : (track && track.coverUrl ? track.coverUrl : "image://theme/icon-m-music")
                smooth: true
            }
        }

        Column {
            id: infoColumn
            anchors.left: coverWrapper.right; anchors.leftMargin: 20
            anchors.right: buttonRow.left; anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Label {
                width: parent.width
                text: track ? track.title || qsTr("Неизвестный трек") : ""
                font.pixelSize: Theme.fontSizeMedium
                font.bold: isPlaying
                color: isPlaying ? c_text_gold : "#E8D8CA"
                truncationMode: TruncationMode.Fade
            }

            Label {
                width: parent.width
                text: track ? track.artist || qsTr("Неизвестный исполнитель") : ""
                font.pixelSize: Theme.fontSizeSmall
                color: c_text_muted
                truncationMode: TruncationMode.Fade
            }
        }

        Row {
            id: buttonRow
            anchors.right: parent.right; anchors.rightMargin: Theme.paddingLarge
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            Label {
                text: formatDuration(track ? track.duration || 0 : 0)
                font.pixelSize: Theme.fontSizeExtraSmall
                color: c_text_muted
                anchors.verticalCenter: parent.verticalCenter
                visible: showDuration && !isDownloading
            }

            BusyIndicator {
                visible: isDownloading; running: visible
                size: BusyIndicatorSize.Small; anchors.verticalCenter: parent.verticalCenter
            }

            IconButton {
                width: 48; height: 48
                visible: showDownloadButton && track && track.trackId && !isDownloaded && !isDownloading
                icon.source: "image://theme/icon-m-download"
                icon.palette.primaryColor: c_text_muted
                onClicked: downloadClicked(track)
            }

            IconButton {
                width: 48; height: 48
                icon.source: isSaved ? "image://theme/icon-m-favorite-selected" : "image://theme/icon-m-favorite"
                icon.palette.primaryColor: isSaved ? c_accent_orange : c_text_muted
                onClicked: isSaved ? playlistManager.removeSavedTrack(trackId) : playlistManager.saveTrack(track)
            }

            IconButton {
                width: 48; height: 48
                icon.source: "image://theme/icon-m-more"
                icon.palette.primaryColor: menuOpen ? c_accent_orange : c_text_muted
                onClicked: trackDelegate.menuOpen = !trackDelegate.menuOpen
            }
        }
    }

    // --- КАСТОМНОЕ КОНТЕКСТНОЕ МЕНЮ (Раскрывающийся блок) ---
    Column {
        id: customMenu
        anchors.top: trackContent.bottom
        width: parent.width
        visible: menuOpen
        opacity: menuOpen ? 1.0 : 0.0
        clip: true

        // Плавное появление элементов
        Behavior on opacity { FadeAnimation { duration: 200 } }

        // Список действий
        Repeater {
            model: [
                { "label": qsTr("Информация"), "action": "info" },
                { "label": qsTr("Текст песни"), "action": "lyrics" },
                { "label": qsTr("Похожие"), "action": "rec" },
                { "label": qsTr("Добавить в плейлист"), "action": "add" }
            ]
            delegate: BackgroundItem {
                width: parent.width
                height: 70

                Row {
                    anchors.centerIn: parent
                    spacing: 20
                    Label {
                        text: modelData.label
                        color: parent.parent.highlighted ? c_accent_orange : c_text_gold
                        font.pixelSize: Theme.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                onClicked: {
                    if (modelData.action === "info") infoClicked(trackDelegate.track)
                    if (modelData.action === "lyrics") lyricsClicked(trackDelegate.track)
                    if (modelData.action === "rec") recommendationsClicked(trackDelegate.track)
                    if (modelData.action === "add") addToPlaylistClicked(trackDelegate.track)
                    trackDelegate.menuOpen = false
                }
            }
        }

        // Кнопка удаления (стилизована под красный акцент)
        BackgroundItem {
            width: parent.width
            height: 70
            visible: true

            Row {
                anchors.centerIn: parent
                spacing: 20
                Label {
                    text: rowId > 0 ? qsTr("Удалить из избранного") : qsTr("Удалить")
                    color: parent.parent.highlighted ? "#FF4444" : c_text_muted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            onClicked: {
                if (rowId > 0) removeClicked(trackDelegate.track)
                else deleteClicked(trackDelegate.track)
                trackDelegate.menuOpen = false
            }
        }

        // Небольшой отступ снизу для красоты
        Item { width: parent.width; height: 10 }
    }

    // --- ОБРАБОТЧИКИ СОБЫТИЙ ---
    onTrackIdChanged: { updateSavedState(); updateDownloadState() }
    Component.onCompleted: { updateSavedState(); updateDownloadState() }
    onClicked: playClicked(trackDelegate.track)

    Connections {
        target: playlistManager
        onTrackSavedChanged: if (trackDelegate.trackId === trackId) isSaved = saved
    }

    Connections {
        target: fileDownloader
        onDownloadProgress: if (trackDelegate.trackId === trackId) isDownloading = true
        onDownloadFinished: {
            if (trackDelegate.trackId === trackId) {
                isDownloading = false; isDownloaded = true
                localCoverPath = fileDownloader.localCoverUrl(trackId)
            }
        }
    }
}
