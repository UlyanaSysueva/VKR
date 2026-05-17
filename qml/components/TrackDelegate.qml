import QtQuick 2.0
import Sailfish.Silica 1.0

ListItem {
    id: trackDelegate
    width: ListView.view ? ListView.view.width : parent.width

    // Увеличенная высота для "дышащего" дизайна ВКР
    contentHeight: 110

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

    // Фон подсвечивается только при нажатии
    Rectangle {
        id: highlightBackground
        anchors.fill: parent
        anchors.margins: Theme.paddingSmall
        radius: 20
        color: trackDelegate.highlighted ? Qt.rgba(255, 255, 255, 0.05) : "transparent"

        // Обводка для активного трека
        border.width: isPlaying ? 1.5 : 0
        border.color: c_accent_orange
    }

    // Обложка (Крупная и скругленная)
    Rectangle {
        id: coverWrapper
        width: 80; height: 80
        radius: 16
        clip: true
        anchors.left: parent.left
        anchors.leftMargin: Theme.paddingLarge
        anchors.verticalCenter: parent.verticalCenter
        color: "#120E0C"

        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            source: {
                if (localCoverPath !== "") return localCoverPath
                return track && track.coverUrl ? track.coverUrl : "image://theme/icon-m-music"
            }
            smooth: true
            cache: false
        }
    }

    // Текстовый блок
    Column {
        id: infoColumn
        anchors.left: coverWrapper.right
        anchors.leftMargin: 20
        anchors.right: buttonRow.left
        anchors.rightMargin: 10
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

    // Ряд кнопок управления
    Row {
        id: buttonRow
        anchors.right: parent.right
        anchors.rightMargin: Theme.paddingLarge
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Label {
            text: formatDuration(track ? track.duration || 0 : 0)
            font.pixelSize: Theme.fontSizeExtraSmall
            color: c_text_muted
            anchors.verticalCenter: parent.verticalCenter
            visible: showDuration && !isDownloading
        }

        // Индикатор загрузки
        BusyIndicator {
            visible: isDownloading
            running: visible
            size: BusyIndicatorSize.Small
            anchors.verticalCenter: parent.verticalCenter
        }

        // Кнопка скачивания
        IconButton {
            width: 48; height: 48
            visible: showDownloadButton && track && track.trackId && !isDownloaded && !isDownloading
            icon.source: "image://theme/icon-m-download"
            icon.palette.primaryColor: c_text_muted
            onClicked: downloadClicked(track)
        }

        // Кнопка Избранного (Звездочка)
        IconButton {
            width: 48; height: 48
            icon.source: isSaved ? "image://theme/icon-m-favorite-selected" : "image://theme/icon-m-favorite"
            icon.palette.primaryColor: isSaved ? c_accent_orange : c_text_muted
            onClicked: isSaved ? playlistManager.removeSavedTrack(trackId) : playlistManager.saveTrack(track)
        }

        // Кнопка Меню
        IconButton {
            width: 48; height: 48
            icon.source: "image://theme/icon-m-menu"
            icon.palette.primaryColor: c_text_muted
            onClicked: trackDelegate.openMenu()
        }
    }

    // --- КОНТЕКСТНОЕ МЕНЮ ---
    menu: Component {
        ContextMenu {
            MenuItem {
                text: qsTr("Информация")
                onClicked: infoClicked(trackDelegate.track)
            }
            MenuItem {
                text: qsTr("Текст песни")
                onClicked: lyricsClicked(trackDelegate.track)
            }
            MenuItem {
                text: qsTr("Похожие")
                onClicked: recommendationsClicked(trackDelegate.track)
            }
            MenuItem {
                text: qsTr("Удалить")
                onClicked: deleteClicked(trackDelegate.track)
            }
            MenuItem {
                text: qsTr("Добавить в плейлист")
                onClicked: addToPlaylistClicked(trackDelegate.track)
            }
            MenuItem {
                text: qsTr("Удалить из плейлиста")
                visible: rowId > 0
                onClicked: removeClicked(trackDelegate.track)
            }
        }
    }

    // --- ОБРАБОТЧИКИ СОБЫТИЙ ---
    onTrackIdChanged: { updateSavedState(); updateDownloadState() }
    Component.onCompleted: { updateSavedState(); updateDownloadState() }
    onClicked: playClicked(trackDelegate.track)

    // Связи с менеджерами
    Connections {
        target: playlistManager
        onTrackSavedChanged: {
            if (trackDelegate.trackId === trackId) isSaved = saved
        }
    }

    Connections {
        target: fileDownloader
        onDownloadProgress: {
            if (trackDelegate.trackId === trackId) isDownloading = true
        }
        onDownloadFinished: {
            if (trackDelegate.trackId === trackId) {
                isDownloading = false
                isDownloaded = true
                localCoverPath = fileDownloader.localCoverUrl(trackId)
            }
        }
        onDownloadError: {
            if (trackDelegate.trackId === trackId) isDownloading = false
        }
    }
}
