import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: lyricsPage
    allowedOrientations: Orientation.All

    // --- ПАЛИТРА (Концепт "Медный матовый") ---
    readonly property color c_bgTop: "#2A1E18"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#8E7A6D"
    readonly property color c_divider: "#2E231D"

    property var track: null
    property string savedLyrics: ""

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: lyricsPage.c_bgTop }
            GradientStop { position: 1.0; color: lyricsPage.c_bgBottom }
        }
    }

    // Атмосферное свечение
    Rectangle {
        width: parent.width * 1.2; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        radius: width / 2
        color: c_accent
        opacity: 0.08
        smooth: true
    }

    SilicaFlickable {
        anchors.fill: parent
        // Оставляем место под BottomPlayerBar
        contentHeight: column.height + 200

        Column {
            id: column
            width: parent.width
            spacing: 20

            // Хедер страницы
            Item {
                width: parent.width
                height: 200

                Column {
                    anchors.fill: parent
                    anchors.margins: 24
                    anchors.topMargin: 60
                    spacing: 8

                    Label {
                        text: track ? track.title : qsTr("Текст песни")
                        font.pixelSize: 38
                        font.bold: true
                        color: lyricsPage.c_textPrimary
                        width: parent.width
                        elide: Text.ElideRight
                    }

                    Label {
                        text: track ? track.artist : qsTr("Исполнитель не указан")
                        font.pixelSize: 20
                        color: lyricsPage.c_accent
                        width: parent.width
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: lyricsPage.c_divider
                        opacity: 0.5
                    }
                }
            }

            // Основная область текста
            Item {
                width: parent.width
                // Динамический расчет высоты, чтобы помещалось на экран
                height: Math.max(400, column.parent.height - 250)

                Rectangle {
                    id: cardContent
                    width: parent.width - 40
                    height: parent.height
                    radius: 30
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: lyricsPage.c_surface

                    // Тонкая полупрозрачная рамка вместо яркой белой
                    border.color: "#15FFFFFF"
                    border.width: 1

                    TextArea {
                        id: lyricsArea
                        anchors.fill: parent
                        anchors.margins: 20
                        color: lyricsPage.c_textPrimary
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: TextEdit.WordWrap

                        // Стилизация Silica TextArea
                        background: null
                        labelVisible: false
                        placeholderText: qsTr("Слова песни еще не записаны...")
                        placeholderColor: lyricsPage.c_textSecondary

                        Component.onCompleted: {
                            if (track && track.trackId) {
                                savedLyrics = playlistManager.getLyrics(track.trackId)
                                if (savedLyrics !== "") lyricsArea.text = savedLyrics
                            }
                        }

                        onTextChanged: {
                            if (track && track.trackId && lyricsArea.text !== savedLyrics) saveTimer.restart()
                        }
                    }
                }
            }
        }

        VerticalScrollDecorator {}
    }

    Timer {
        id: saveTimer
        interval: 1500
        running: false
        repeat: false
        onTriggered: {
            if (track && track.trackId) {
                playlistManager.saveLyrics(track.trackId, lyricsArea.text)
                savedLyrics = lyricsArea.text
                console.log("Lyrics autosaved for:", track.title)
            }
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
