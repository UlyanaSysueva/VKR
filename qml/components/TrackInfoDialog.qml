import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: trackInfoDialog
    canAccept: true

    property var track: null

    // --- ПАЛИТРА ---
    readonly property color c_bgTop: "#261A14"
    readonly property color c_bgBottom: "#0F0B09"
    readonly property color c_cardTop: "#2B211C"
    readonly property color c_cardBottom: "#171210"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F6EADF"
    readonly property color c_textSecondary: "#BDAA99"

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

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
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

            // Отступ вместо удаленной верхней панели
            Item {
                width: parent.width
                height: Theme.paddingLarge * 2
            }

            // Обложка
            Item {
                width: 320; height: 320
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 1.1; height: width
                    radius: width / 2
                    color: c_accent
                    opacity: 0.08
                    smooth: true
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 36
                    clip: true
                    color: "#1A1411"
                    border.width: 1
                    border.color: "#25FFFFFF"
                    Image {
                        anchors.fill: parent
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

            // Основные заголовки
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

            // ИНФОРМАЦИОННАЯ ПАНЕЛЬ
            Rectangle {
                width: parent.width - 40
                anchors.horizontalCenter: parent.horizontalCenter
                height: infoRows.implicitHeight + 70
                radius: 40
                gradient: Gradient {
                    GradientStop { position: 0.0; color: c_cardTop }
                    GradientStop { position: 1.0; color: c_cardBottom }
                }
                border.width: 1
                border.color: "#15FFFFFF"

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
                                opacity: 0.9
                            }
                            Label {
                                width: parent.width
                                text: modelData.v
                                font.pixelSize: 27
                                color: c_textPrimary
                                wrapMode: Text.WordWrap
                                opacity: 0.8
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: "#10FFFFFF"
                                anchors.topMargin: 10
                                visible: index < infoRows.rows.length - 1
                            }
                        }
                    }
                }
            }
        }
    }

    // Позволяет закрыть диалог тапом по фону
    onClicked: accept()
}
