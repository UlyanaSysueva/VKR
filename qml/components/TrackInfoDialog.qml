import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: trackInfoDialog
    canAccept: true

    // Ссылка на глобальную тему
    readonly property bool isDark: appWindow.isDark

    /* ==========
       АДАПТИВНАЯ ПАЛИТРА
       ==========
    */
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property color c_cardBottom: appWindow.c_cardBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accentSoft: appWindow.c_accentSoft
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    property var track: null

    Gradient {
        id: darkCardGradient
        GradientStop { position: 0.0; color: c_cardTop }
        GradientStop { position: 1.0; color: c_cardBottom }
    }

    function formatDuration(ms) {
        if (!ms || ms <= 0) return "-"
        var sec = Math.floor(ms / 1000), min = Math.floor(sec / 60)
        sec = sec % 60
        return min + ":" + (sec < 10 ? "0" + sec : sec)
    }

    function formatFileSize(bytes) {
        if (!bytes || bytes <= 0) return "-"
        if (bytes < 1024) return bytes + " B"
        if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KB"
        return (bytes / (1024 * 1024)).toFixed(1) + " MB"
    }

    // Основной фон диалога
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: infoColumn.height + Theme.paddingLarge * 2

        Column {
            id: infoColumn
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 35

            Item {
                width: parent.width
                height: Theme.paddingLarge * 2
            }

            // Обложка с медным контуром
            Item {
                width: 320; height: 320
                anchors.horizontalCenter: parent.horizontalCenter

                // Мягкое свечение
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 1.1; height: width
                    radius: width / 2
                    color: c_accent
                    opacity: isDark ? 0.08 : 0.15
                    smooth: true
                }

                // Рамка обложки (градиент как у кнопки Play)
                Rectangle {
                    anchors.fill: parent
                    radius: 36
                    clip: true
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: c_accentSoft }
                        GradientStop { position: 1.0; color: c_accent }
                    }
                    border.width: 1
                    border.color: isDark ? "#25FFFFFF" : "#15000000"

                    Image {
                        anchors.fill: parent
                        anchors.margins: 6 // Контур
                        fillMode: Image.PreserveAspectCrop
                        source: {
                            var tid = track ? track.trackId : ""
                            if (tid !== "" && typeof fileDownloader !== "undefined" && fileDownloader.isDownloaded(tid)) {
                                var local = fileDownloader.localCoverUrl(tid)
                                if (local !== "") return local
                            }
                            return track && track.coverUrl ? track.coverUrl : "image://theme/icon-m-music"
                        }
                    }
                }
            }

            // Заголовки
            Column {
                width: parent.width - 60
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Label {
                    width: parent.width
                    text: track ? track.title || qsTr("Неизвестный трек") : "-"
                    font.pixelSize: 42
                    font.bold: true
                    color: c_textPrimary
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
                Label {
                    width: parent.width
                    text: track ? track.artist || qsTr("Неизвестный исполнитель") : "-"
                    font.pixelSize: 26
                    color: c_accent
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }

            // Информационная карточка
            Rectangle {
                width: parent.width - 40
                anchors.horizontalCenter: parent.horizontalCenter
                height: infoRows.implicitHeight + 70
                radius: 40
                color: isDark ? "transparent" : "#FFFFFF"
                gradient: isDark ? darkCardGradient : null
                border.width: isDark ? 1 : 0
                border.color: "#15FFFFFF"

                // Тень для светлой темы
                layer.enabled: !isDark
                layer.effect: Qt.createQmlObject("import QtGraphicalEffects 1.0; DropShadow { blur: 20; color: '#15000000'; verticalOffset: 8 }", parent)

                Column {
                    id: infoRows
                    width: parent.width - 70
                    anchors.centerIn: parent
                    spacing: 30

                    property var rows: [
                        { "l": qsTr("Время"), "v": (track && track.duration) ? formatDuration(track.duration) : "-" },
                        { "l": qsTr("Альбом"), "v": (track && track.album) ? track.album : "-" },
                        { "l": qsTr("Источник"), "v": track && track.source ? track.source : "local" },
                        { "l": qsTr("Размер"), "v": (track && track.fileSize) ? formatFileSize(track.fileSize) : "-" },
                        { "l": qsTr("ID"), "v": track && track.trackId ? track.trackId : "-" }
                    ]

                    Repeater {
                        model: infoRows.rows
                        delegate: Column {
                            width: infoRows.width
                            spacing: 6

                            Label {
                                text: modelData.l
                                font.pixelSize: 27
                                font.bold: true
                                color: c_accent
                            }
                            Label {
                                width: parent.width
                                text: modelData.v
                                font.pixelSize: 27
                                color: c_textPrimary
                                wrapMode: Text.WordWrap
                                opacity: 0.9
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: isDark ? "#10FFFFFF" : "#10000000"
                                visible: index < infoRows.rows.length - 1
                            }
                        }
                    }
                }
            }
        }
    }

    onClicked: accept()
}
