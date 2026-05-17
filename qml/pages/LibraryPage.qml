import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: libraryPage
    allowedOrientations: Orientation.All

    // Ссылка на глобальное состояние из ApplicationWindow
    readonly property bool isDark: appWindow.isDark

    /*
    ==========
    ПАЛИТРА (Устраняем системную синеву)
    ==========
    */
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: c_accent
        // Это свойство отвечает за цвет иконок при нажатии в Silica-компонентах
        primaryColor: c_textPrimary
    }

    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property color c_cardBottom: appWindow.c_cardBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accentSoft: appWindow.c_accentSoft
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    // Глубокий фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Мягкое свечение
    Rectangle {
        width: parent.width * 1.6; height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        color: c_accent
        opacity: isDark ? 0.07 : 0.12
        smooth: true
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        spacing: 20
        clip: true

        header: Item {
            width: listView.width
            height: 200

            IconButton {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.top: parent.top
                anchors.topMargin: 20
                icon.source: isDark ? Qt.resolvedUrl("../icons/icon-m-sun.svg") : Qt.resolvedUrl("../icons/icon-m-moon.svg")

                // ФИКС: Явно задаем цвет и отключаем системное подсвечивание
                icon.color: down ? c_textPrimary : c_accent

                onClicked: appWindow.isDark = !appWindow.isDark
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 34
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    text: qsTr("Медиатека")
                    font.pixelSize: 48
                    font.bold: true
                    color: c_textPrimary
                }
                Label {
                    text: qsTr("Ваша музыкальная коллекция")
                    font.pixelSize: 20
                    color: c_textSecondary
                }
            }
        }

        model: ListModel {
            ListElement { name: "Локальные файлы"; desc: "Музыка на устройстве"; icon: "image://theme/icon-m-folder"; page: "LocalMusicPage" }
            ListElement { name: "Jamendo"; desc: "Свободная музыка"; icon: "image://theme/icon-m-cloud"; page: "JamendoPage" }
            ListElement { name: "Рекомендации"; desc: "Подобрано для вас"; icon: "image://theme/icon-m-like"; page: "RecommendationsPage" }
            ListElement { name: "Плейлисты"; desc: "Ваши подборки"; icon: "image://theme/icon-m-list"; page: "PlaylistsPage" }
            ListElement { name: "Сохранённые треки"; desc: "Быстрый доступ"; icon: "image://theme/icon-m-favorite"; page: "SavedTracksPage" }
        }

        delegate: BackgroundItem {
            id: delegateItem
            width: listView.width
            height: 146
            highlightedColor: "transparent"

            Rectangle {
                anchors.fill: cardContainer
                anchors.topMargin: 4
                radius: 32
                color: Qt.rgba(0, 0, 0, 0.1)
                visible: !isDark
            }

            Rectangle {
                id: cardContainer
                width: parent.width - 40
                height: 128
                anchors.centerIn: parent
                radius: 32
                color: isDark ? "transparent" : "#FFFFFF"

                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: delegateItem.highlighted
                               ? (isDark ? "#45342A" : "#F0F0F0")
                               : c_cardTop
                    }
                    GradientStop {
                        position: 1.0
                        color: delegateItem.highlighted
                               ? (isDark ? "#2A1E18" : "#E8D8CA")
                               : c_cardBottom
                    }
                }

                border.width: isDark ? 1 : 0
                border.color: delegateItem.highlighted ? c_accent : Qt.rgba(255, 255, 255, 0.06)

                Item {
                    anchors.fill: parent

                    Rectangle {
                        id: iconBackground
                        width: 80; height: 80; radius: 26
                        anchors.left: parent.left; anchors.leftMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: isDark ? "#3D2D24" : "#F6EADF" }
                            GradientStop { position: 1.0; color: isDark ? "#251B15" : "#E8D8CA" }
                        }
                        Icon {
                            anchors.centerIn: parent
                            width: 52; height: 52
                            source: model.icon

                            // ФИКС: Используем c_textPrimary при нажатии, чтобы не было синего
                            color: delegateItem.highlighted ? c_textPrimary : c_accentSoft
                        }
                    }

                    Column {
                        anchors.left: iconBackground.right; anchors.leftMargin: 24
                        anchors.right: chevron.left; anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Label {
                            width: parent.width
                            text: model.name
                            font.pixelSize: 30; font.bold: true
                            color: c_textPrimary
                        }
                        Label {
                            width: parent.width
                            text: model.desc
                            font.pixelSize: 18
                            color: delegateItem.highlighted ? c_textPrimary : c_textSecondary
                        }
                    }

                    Rectangle {
                        id: chevron
                        width: 80; height: 80; radius: 26
                        anchors.right: parent.right; anchors.rightMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        color: isDark ? Qt.rgba(0, 0, 0, 0.2) : Qt.rgba(0, 0, 0, 0.05)
                        border.width: isDark ? 1 : 0
                        border.color: delegateItem.highlighted ? c_accent : "#15FFFFFF"
                        Icon {
                            anchors.centerIn: parent
                            source: "image://theme/icon-m-right"
                            width: 52; height: 52

                            // ФИКС: Здесь тоже явно подменяем цвет
                            color: delegateItem.highlighted ? c_accent : c_textSecondary
                        }
                    }
                }
            }

            onClicked: {
                if (model.page === "RecommendationsPage") {
                    var allTracks = []
                    var saved = playlistManager.getSavedTracks()
                    for (var i = 0; i < saved.length; i++) allTracks.push(saved[i])
                    var local = localMusic.getLocalTracks()
                    for (var j = 0; j < local.length; j++) allTracks.push(local[j])
                    var currentTrackObj = null
                    if (player.currentTitle !== "") {
                        currentTrackObj = {
                            "trackId": player.currentTrackId,
                            "title": player.currentTitle,
                            "artist": player.currentArtist,
                            "album": player.currentAlbum
                        }
                    }
                    pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), {
                        "currentTrack": currentTrackObj,
                        "sourceTracks": allTracks
                    })
                } else {
                    pageStack.push(Qt.resolvedUrl(model.page + ".qml"))
                }
            }
        }

        footer: Item { width: parent.width; height: bottomBar.height + 40 }
        VerticalScrollDecorator { color: c_accent }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 20
    }
}
