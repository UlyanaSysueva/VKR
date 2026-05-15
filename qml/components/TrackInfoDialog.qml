import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: trackInfoDialog
    canAccept: true
    acceptDestination: null

    property var track: null

    function formatDuration(ms) {
        if (ms <=0) return "-"
        var sec = Math.floor(ms /1000)
        var min = Math.floor(sec /60)
        sec = sec %60
        return min + ":" + (sec <10 ? "0" + sec : sec)
    }

    function formatFileSize(bytes) {
        if (!bytes) return "-"
        if (bytes <1024) return bytes + " B"
        if (bytes <1024 *1024) return (bytes /1024).toFixed(1) + " KB"
        return (bytes / (1024 *1024)).toFixed(1) + " MB"
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: infoColumn.height + Theme.paddingLarge *2

        Column {
            id: infoColumn
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.paddingLarge
            spacing: Theme.paddingLarge *2

            Image {
                id: coverImage
                anchors.horizontalCenter: parent.horizontalCenter
                width: Theme.iconSizeLarge *2
                height: Theme.iconSizeLarge *2
                fillMode: Image.PreserveAspectCrop
                source: {
                    var tid = track ? track.trackId : ""
                    if (tid !== "" && fileDownloader.isDownloaded(tid)) {
                        var local = fileDownloader.localCoverUrl(tid)
                        if (local !== "") return local
                    }
                    return track && track.coverUrl ? track.coverUrl : "image://theme/icon-m-music"
                }
            }

            Label {
                anchors.left: parent.left
                anchors.right: parent.right
                text: track ? track.title || "-" : "-"
                font.pixelSize: Theme.fontSizeLarge
                color: Theme.primaryColor
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Label {
                anchors.left: parent.left
                anchors.right: parent.right
                text: track ? track.artist || "-" : "-"
                font.pixelSize: Theme.fontSizeMedium
                color: Theme.secondaryColor
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                height: infoRows.implicitHeight + Theme.paddingMedium *2
                radius: Theme.paddingMedium
                color: "#332196F3"

                Column {
                    id: infoRows
                    width: parent.width - Theme.paddingMedium * 2
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: Theme.paddingMedium
                    spacing: Theme.paddingSmall

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("Длительность")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }
                        Label {
                            text: track ? formatDuration(track.duration) : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("Альбом")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }
                        Label {
                            text: track ? track.album || "-" : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                            width: parent.width *0.65 - Theme.paddingMedium
                            wrapMode: Text.WordWrap
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("Источник")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }
                        Label {
                            text: track ? track.source || "-" : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("ID")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }
                        Label {
                            text: track ? track.trackId : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                            width: parent.width *0.65 - Theme.paddingMedium
                            wrapMode: Text.WordWrap
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("Размер файла")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }
                        Label {
                            text: track && track.fileSize ? formatFileSize(track.fileSize) : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingMedium
                        Label {
                            width: parent.width *0.35
                            text: qsTr("URL")
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.primaryColor
                        }

                        Label {
                            text: track && track.url ? track.url : "-"
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                            width: parent.width *0.65 - Theme.paddingMedium
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }
}
