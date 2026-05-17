import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: libraryPage
    allowedOrientations: Orientation.All

    /*
        ==========
        PALETTE (Dark Roast Premium)
        ==========
    */
    property bool isDarkTheme: true
    readonly property color c_bgTop: "#261A14"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_cardTop: "#2B211C"
    readonly property color c_cardBottom: "#171210"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_accentSoft: "#C58B56"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#BDAA99"

    /*
        ==========
        BACKGROUND
        ==========
    */
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    // Увеличенное мягкое свечение
    Rectangle {
        width: parent.width * 1.6; height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        color: c_accent
        opacity: 0.07
        smooth: true
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        spacing: 20 // Больше воздуха между крупными карточками
        clip: true

        header: Item {
            width: listView.width
            height: 200 // Увеличил высоту шапки

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 34
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Label {
                    text: qsTr("Медиатека")
                    font.pixelSize: 48 // Крупный заголовок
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
            height: 146 // Вернул крупную высоту

            Rectangle {
                id: cardContainer
                width: parent.width - 40 // Чуть шире
                height: 128 // Сама карточка стала выше
                anchors.centerIn: parent
                radius: 32 // Более скругленные углы для "мягкости"

                gradient: Gradient {
                    GradientStop { position: 0.0; color: delegateItem.highlighted ? "#352923" : c_cardTop }
                    GradientStop { position: 1.0; color: delegateItem.highlighted ? "#1E1613" : c_cardBottom }
                }

                border.width: 1
                border.color: delegateItem.highlighted ? Qt.rgba(197, 139, 86, 0.5) : Qt.rgba(255, 255, 255, 0.06)

                // Эффект внутреннего объема
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "transparent"
                    border.width: 1
                    border.color: "#15FFFFFF"
                    anchors.margins: 1
                }

                Item {
                    anchors.fill: parent

                    // Крупная иконка в подложке
                    Rectangle {
                        id: iconBackground
                        width: 80; height: 80
                        radius: 26
                        anchors.left: parent.left
                        anchors.leftMargin: 24
                        anchors.verticalCenter: parent.verticalCenter

                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#3D2D24" }
                            GradientStop { position: 1.0; color: "#251B15" }
                        }

                        Icon {
                            anchors.centerIn: parent
                            width: 38; height: 38
                            source: model.icon
                            color: c_accentSoft
                        }
                    }

                    Column {
                        anchors.left: iconBackground.right
                        anchors.leftMargin: 24
                        anchors.right: chevron.left
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Label {
                            width: parent.width
                            text: model.name
                            font.pixelSize: 30 // Вернул крупный шрифт
                            font.bold: true
                            color: c_textPrimary
                            truncationMode: TruncationMode.Fade
                        }

                        Label {
                            width: parent.width
                            text: model.desc
                            font.pixelSize: 18
                            color: c_textSecondary
                            truncationMode: TruncationMode.Fade
                        }
                    }

                    // Крупная кнопка перехода
                    Rectangle {
                        id: chevron
                        width: 50; height: 50
                        radius: 25
                        anchors.right: parent.right
                        anchors.rightMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        color: Qt.rgba(0, 0, 0, 0.2)
                        border.width: 1
                        border.color: "#15FFFFFF"

                        Icon {
                            anchors.centerIn: parent
                            source: "image://theme/icon-m-right"
                            color: c_textSecondary
                            width: 32; height: 32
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
        VerticalScrollDecorator {}
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 20
    }
}
