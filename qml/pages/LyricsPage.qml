import QtQuick 2.0
import Sailfish.Silica 1.0
import QtGraphicalEffects 1.0
import "../components"

Page {
    id: lyricsPage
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

    // Светлый цвет для заголовка (всегда читаемый)
    readonly property color c_headerTitle: "#2A1E18"

    property var track: null
    property string savedLyrics: ""

    // Устраняем синеву выделения текста
    palette {
        highlightColor: c_accent
        primaryColor: c_textPrimary
    }

    // Фоновый градиент страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Атмосферное свечение в верхней части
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

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + 250 // Запас под BottomPlayerBar
        interactive: true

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
                        color: c_headerTitle
                        width: parent.width
                        elide: Text.ElideRight
                    }

                    Label {
                        text: track ? track.artist : qsTr("Исполнитель не указан")
                        font.pixelSize: 20
                        color: c_accent
                        width: parent.width
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: c_divider
                        opacity: 0.5
                    }
                }
            }

            // Основная область текста (Карточка)
            Item {
                width: parent.width
                height: Math.max(500, column.parent.height - 300)

                Rectangle {
                    id: cardContent
                    width: parent.width - 40
                    height: parent.height
                    radius: 30
                    anchors.horizontalCenter: parent.horizontalCenter

                    // Цвет карточки: темный или белый
                    color: isDark ? c_surface : "#FFFFFF"

                    // Вместо DropShadow используем четкую рамку, чтобы избежать ошибок OpenGL
                    border.color: isDark ? "#15FFFFFF" : "#20000000"
                    border.width: 1

                    TextArea {
                        id: lyricsArea
                        anchors.fill: parent
                        anchors.margins: 10
                        color: isDark ? c_textPrimary : "#2A1E18"
                        font.pixelSize: Theme.fontSizeMedium
                        wrapMode: TextEdit.WordWrap

                        background: null
                        labelVisible: false
                        placeholderText: qsTr("Слова песни еще не записаны...")
                        placeholderColor: c_textSecondary

                        Component.onCompleted: {
                            if (track && track.trackId) {
                                savedLyrics = playlistManager.getLyrics(track.trackId)
                                if (savedLyrics !== "") lyricsArea.text = savedLyrics
                            }
                        }

                        onTextChanged: {
                            if (track && track.trackId && lyricsArea.text !== savedLyrics) {
                                saveTimer.restart()
                            }
                        }
                    }
                }
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    // Таймер автосохранения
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

    // Нижняя панель плеера
    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
}
