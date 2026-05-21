import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: categoryPage
    allowedOrientations: Orientation.All

    // Свойства, которые мы передаем при открытии
    property string categoryName: "" // Имя исполнителя или альбома
    property string categoryType: "" // "artist" или "album"
    property var fullLibraryModel    // Ссылка на полную модель из LocalMusicPage

    readonly property bool isDark: appWindow.isDark
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_surface: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accentSoft: appWindow.c_accentSoft
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    property string currentTrackId: player ? (player.currentTrackId || "") : ""

    // Фон с градиентом
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    // Мягкое свечение в стиле оригинального интерфейса плеера
    Rectangle {
        width: parent.width * 1.2; height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        color: c_accent
        opacity: isDark ? 0.08 : 0.12
        smooth: true
    }

    // Нормализованный заголовок фиксированной высоты
    Item {
        id: headerBlock
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 200

        Column {
            id: titleColumn
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.top: parent.top
            anchors.topMargin: 24
            spacing: 8

            Label {
                text: categoryName
                font.pixelSize: 42
                font.bold: true
                color: c_textPrimary
                width: parent.width
                elide: Text.ElideRight
            }

            Label {
                text: categoryType === "artist" ? qsTr("Исполнитель") : qsTr("Альбом")
                font.pixelSize: 18
                color: c_accent
                textFormat: Text.UpperCase
            }

            Label {
                text: qsTr("Треков в категории: %1").arg(categoryModel.count)
                font.pixelSize: 16
                color: c_textSecondary
            }
        }
    }

    SilicaListView {
        id: listView
        anchors.top: headerBlock.bottom
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        model: categoryModel
        clip: true
        spacing: 12
        interactive: true

        delegate: Loader {
            id: delegateLoader
            width: listView.width
            sourceComponent: trackComp

            onLoaded: {
                var itemData = listView.model.get(index)
                if (!itemData) return

                item.itemData = {
                    "trackId": itemData.trackId || "",
                    "title": itemData.title || "Unknown",
                    "artist": itemData.artist || "Unknown",
                    "album": itemData.album || "",
                    "url": itemData.url || "",
                    "coverUrl": itemData.coverUrl || "",
                    "duration": itemData.duration || 0,
                    "source": itemData.source || "local"
                }
                item.itemIndex = index
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    // --- КОМПОНЕНТ ДЛЯ ДЕЛЕГАТА ТРЕКА ---
    Component {
        id: trackComp
        TrackDelegate {
            property var itemData: ({})
            property int itemIndex: -1

            track: itemData
            isPlaying: track &&
                       currentTrackId === track.trackId &&
                       player.isPlaying

            onClicked: playFromCategory(itemIndex)

            onPlayClicked: {
                if (player.currentTrackId === track.trackId && player.isPlaying) {
                    player.pause()
                } else {
                    playFromCategory(itemIndex)
                }
            }

            onAddToPlaylistClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            onInfoClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            onLyricsClicked: pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            onRecommendationsClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
            onDeleteClicked: {
                if (localMusic.deleteLocalTrack(track.trackId)) {
                    categoryModel.remove(itemIndex)
                }
            }
        }
    }

    ListModel { id: categoryModel }

    function playFromCategory(targetIndex) {
        var queue = []
        for (var i = 0; i < categoryModel.count; i++) {
            var item = categoryModel.get(i)
            queue.push({
                "trackId": item.trackId,
                "title": item.title,
                "artist": item.artist,
                "album": item.album,
                "url": item.url,
                "coverUrl": item.coverUrl || "",
                "duration": item.duration || 0,
                "source": item.source || "local"
            })
        }
        player.setQueue(queue)
        player.playTrackAt(targetIndex)
    }

    Component.onCompleted: {
        categoryModel.clear()
        if (!fullLibraryModel) return

        // Фильтруем общую библиотеку по переданному имени с явным приведением к типам
        for (var i = 0; i < fullLibraryModel.count; i++) {
            var item = fullLibraryModel.get(i)
            var match = false
            if (categoryType === "artist") {
                match = (item.artist === categoryName)
            } else {
                match = (item.album === categoryName)
            }

            if (match) {
                categoryModel.append({
                    "trackId": item.trackId || "",
                    "title": item.title || "Unknown",
                    "artist": item.artist || "Unknown",
                    "album": item.album || "",
                    "url": item.url || "",
                    "coverUrl": item.coverUrl || "",
                    "duration": item.duration || 0,
                    "source": item.source || "local"
                })
            }
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
