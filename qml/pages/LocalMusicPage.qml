import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: localMusicPage
    allowedOrientations: Orientation.All

    // Константы палитры "Dark Roast"
    readonly property color c_bg: "#120D0A"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#B97842"
    readonly property color c_text_primary: "#F6EADF"
    readonly property color c_text_secondary: "#8E7A6D"

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // Глубокий матовый фон всей страницы
    Rectangle {
        anchors.fill: parent
        color: localMusicPage.c_bg
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        clip: true
        spacing: 20 // Увеличили отступ для "воздушности"
        model: localTracksModel

        header: Item {
            width: listView.width
            height: 160
            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 24
                anchors.top: parent.top
                anchors.topMargin: 60
                spacing: 10

                Label {
                    text: qsTr("Локальные файлы")
                    font.pixelSize: 42
                    font.bold: true
                    color: c_text_primary
                }
                Label {
                    text: qsTr("Треков: %1").arg(localTracksModel.count)
                    font.pixelSize: 20
                    color: c_accent
                }
            }
        }

        delegate: ListItem {
            id: trackDelegate
            width: listView.width
            contentHeight: 140 // Увеличили высоту элемента

            property var trackData: {
                "trackId": model.trackId || "",
                "title": model.title || "",
                "artist": model.artist || "",
                "duration": model.duration || 0,
                "coverUrl": model.coverUrl || ""
            }

            property bool isPlaying: currentTrackId === trackData.trackId

            // Фоновая подложка элемента (чисто матовая)
            Rectangle {
                id: cardBody
                width: parent.width - 32
                height: 120
                anchors.centerIn: parent
                radius: 20

                // Едва заметная подсветка при нажатии или активном треке
                color: trackDelegate.highlighted ? Qt.rgba(255, 255, 255, 0.05) : "transparent"

                // Обводка ТОЛЬКО для играющего трека
                border.width: isPlaying ? 2 : 0
                border.color: c_accent

                // Укрупненная обложка
                Rectangle {
                    id: coverWrapper
                    width: 90; height: 90
                    radius: 15
                    clip: true
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#000000"

                    Image {
                        anchors.fill: parent
                        source: trackData.coverUrl !== "" ? trackData.coverUrl : "image://theme/icon-m-music"
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                    }
                }

                // Текстовый блок (Максимально крупно)
                Column {
                    anchors.left: coverWrapper.right
                    anchors.leftMargin: 25
                    anchors.right: controlsRow.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Label {
                        width: parent.width
                        text: trackData.title || qsTr("Неизвестный трек")
                        color: isPlaying ? c_text_primary : "#E8D8CA"
                        font.pixelSize: 32 // Очень крупно
                        font.bold: isPlaying
                        truncationMode: TruncationMode.Fade
                    }

                    Label {
                        width: parent.width
                        text: trackData.artist || qsTr("Неизвестный исполнитель")
                        color: c_text_secondary
                        font.pixelSize: 24 // Крупно
                        truncationMode: TruncationMode.Fade
                    }
                }

                // Кнопки управления
                Row {
                    id: controlsRow
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 15

                    Label {
                        text: formatTime(trackData.duration)
                        font.pixelSize: 20
                        color: c_text_secondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    IconButton {
                        property bool isSaved: playlistManager.isTrackSaved(trackData.trackId)
                        icon.source: isSaved ? "image://theme/icon-m-favorite-selected" : "image://theme/icon-m-favorite"
                        icon.palette.primaryColor: isSaved ? c_accent : c_text_secondary
                        onClicked: isSaved ? playlistManager.removeSavedTrack(trackData.trackId) : playlistManager.saveTrack(trackData)
                    }

                    IconButton {
                        icon.source: "image://theme/icon-m-menu"
                        icon.palette.primaryColor: c_text_secondary
                        onClicked: trackDelegate.openMenu()
                    }
                }
            }

            onClicked: {
                if (isPlaying && player.isPlaying) player.pause()
                else player.playTrack(trackData) // Предполагаем метод в твоем плеере
            }

            menu: Component {
                ContextMenu {
                    MenuItem {
                        text: qsTr("Информация")
                        color: highlighted ? c_accent : c_text_primary
                        onClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": trackDelegate.trackData })
                    }
                    MenuItem {
                        text: qsTr("Добавить в плейлист")
                        color: highlighted ? c_accent : c_text_primary
                        onClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": trackDelegate.trackData })
                    }
                    MenuItem {
                        text: qsTr("Удалить")
                        color: highlighted ? "#FF4444" : c_text_primary
                        onClicked: console.log("Удаление...")
                    }
                }
            }
        }

        footer: Item { width: parent.width; height: 160 }
        VerticalScrollDecorator {}
    }

    function formatTime(ms) {
        if (!ms || ms <= 0) return "0:00"
        var total = Math.floor(ms / 1000)
        var m = Math.floor(total / 60)
        var s = total % 60
        return m + ":" + (s < 10 ? "0" + s : s)
    }

    ListModel { id: localTracksModel }

    Connections {
        target: localMusic
        onScanFinished: {
            localTracksModel.clear()
            for (var i = 0; i < tracks.length; i++) localTracksModel.append(tracks[i])
        }
    }

    Component.onCompleted: localMusic.scanMusicFolders()

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 100
    }
}
