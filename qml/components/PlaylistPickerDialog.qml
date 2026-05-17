import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: root

    property var track: null

    // Ссылка на глобальную тему
    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    // --- СИНХРОНИЗАЦИЯ ПАЛИТРЫ (Зачистка системной синевы) ---
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_cardTop : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    // Фоновый градиент всего диалога
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.c_bgTop }
            GradientStop { position: 1.0; color: root.c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: playlistManager.playlistNames
        clip: true

        header: Item {
            width: parent.width
            height: 160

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
                    opacity: 0.9
                }
            }
        }

        delegate: BackgroundItem {
            id: delegateItem
            width: parent.width
            height: 120

            // Убираем системную заливку, чтобы использовать нашу кастомную карточку
            highlightedColor: "transparent"

            property int playlistId: playlistManager.playlistIds[index]

            // Динамическая карточка плейлиста
            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.paddingSmall
                anchors.leftMargin: Theme.paddingLarge
                anchors.rightMargin: Theme.paddingLarge
                radius: 25

                // В светлой теме — белая карточка, в темной — в цвет сурфейса
                color: {
                    if (delegateItem.highlighted) {
                        return Qt.lighter(c_accent, 1.8) // Легкий отблеск при нажатии
                    }
                    return isDark ? c_cardTop : "#FFFFFF"
                }

                border.width: delegateItem.highlighted ? 2 : 1
                border.color: delegateItem.highlighted ? c_accent : (isDark ? "#15FFFFFF" : "#10000000")

                // Мягкая тень для светлой темы
                layer.enabled: !isDark
                layer.effect: Qt.createQmlObject("import QtGraphicalEffects 1.0; DropShadow { blur: 15; color: '#10000000'; verticalOffset: 4 }", parent)

                Behavior on color { ColorAnimation { duration: 150 } }
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: Theme.paddingLarge * 2
                anchors.rightMargin: Theme.paddingLarge * 2
                spacing: 25

                // Иконка плейлиста
                Icon {
                    source: "image://theme/icon-m-file-audio"
                    anchors.verticalCenter: parent.verticalCenter
                    color: delegateItem.highlighted ? c_accent : c_textSecondary
                }

                Label {
                    text: modelData
                    anchors.verticalCenter: parent.verticalCenter
                    color: delegateItem.highlighted ? c_accent : c_textPrimary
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

        // Полоса прокрутки в цвет акцента
        VerticalScrollDecorator { color: c_accent }
    }
}
