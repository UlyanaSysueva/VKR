import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: root

    property var track: null

    // --- СИНХРОНИЗАЦИЯ ПАЛИТРЫ (Зачистка синевы) ---
    palette {
        highlightColor: Qt.rgba(165/255, 106/255, 58/255, 0.15) // Наш медный c_accent
        highlightBackgroundColor: "#1A1411" // Наш c_surface
        primaryColor: "#F5E9DE" // c_textPrimary
    }

    // --- ФИРМЕННАЯ ПАЛИТРА ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#120D0A"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F5E9DE"
    readonly property color c_surface: "#1A1411"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.c_bgTop }
            GradientStop { position: 1.0; color: root.c_bgBottom }
        }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: playlistManager.playlistNames
        clip: true

        header: Item {
            width: parent.width
            height: 140

            Column {
                anchors.left: parent.left
                anchors.leftMargin: Theme.paddingLarge
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Theme.paddingMedium
                spacing: 4

                Label {
                    text: qsTr("Добавить в...")
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    color: c_textPrimary
                }

                Label {
                    text: track ? (track.title || "") : ""
                    font.pixelSize: Theme.fontSizeTiny
                    color: c_accent
                    width: listView.width - Theme.paddingLarge * 2
                    truncationMode: TruncationMode.Fade
                }
            }
        }

        delegate: BackgroundItem {
            id: delegateItem
            width: parent.width
            height: 110

            // ФИКС: Убираем системную синюю заливку фона
            highlightedColor: "transparent"

            property int playlistId: playlistManager.playlistIds[index]

            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.paddingSmall
                anchors.leftMargin: Theme.paddingLarge
                anchors.rightMargin: Theme.paddingLarge
                radius: 20
                // Используем наш медный оттенок для подсветки карточки
                color: delegateItem.highlighted ? Qt.rgba(165/255, 106/255, 58/255, 0.15) : c_surface

                border.width: delegateItem.highlighted ? 1.5 : 0
                border.color: c_accent

                Behavior on color { ColorAnimation { duration: 100 } }
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: Theme.paddingLarge * 2
                anchors.rightMargin: Theme.paddingLarge * 2
                spacing: 25

                Label {
                    text: modelData
                    anchors.verticalCenter: parent.verticalCenter
                    // Гарантируем, что текст остается в кремовых тонах
                    color: delegateItem.highlighted ? c_textPrimary : "#E8D8CA"
                    font.pixelSize: Theme.fontSizeMedium
                    truncationMode: TruncationMode.Fade
                    width: parent.width - 120
                }
            }

            onClicked: {
                if (track && !playlistManager.isTrackInPlaylist(playlistId, track.trackId)) {
                    playlistManager.addTrackToPlaylist(playlistId, track)
                }
                root.accept()
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }
}
