import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: aboutPage
    allowedOrientations: Orientation.All

    readonly property color c_bgTopLeft: "#2A1E18"
    readonly property color c_bgBottomRight: "#120D0A"
    readonly property color c_surface: "#1A1411"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_textPrimary: "#F5E9DE"
    readonly property color c_textSecondary: "#BDAA99"
    readonly property color c_divider: "#2E231D"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: aboutPage.c_bgTopLeft }
            GradientStop { position: 1.0; color: aboutPage.c_bgBottomRight }
        }
    }

    SilicaFlickable {
        id: flickable
        anchors.fill: parent
        contentHeight: column.height + Theme.itemSizeLarge

        Column {
            id: column
            width: parent.width
            anchors.top: parent.top
            spacing: Theme.paddingLarge

            Item {
                width: parent.width
                height: 180

                Column {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    spacing: 16

                    Label {
                        text: qsTr("О приложении")
                        font.pixelSize: 36
                        font.bold: true
                        color: aboutPage.c_textPrimary
                    }

                    Label {
                        text: qsTr("MAurora — музыкальный плеер для Aurora OS")
                        font.pixelSize: 16
                        color: aboutPage.c_textSecondary
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: aboutPage.c_divider
                    }
                }
            }

            Item {
                width: parent.width
                height: 220

                Rectangle {
                    id: shadowEffect
                    width: parent.width - 40
                    height: 200
                    radius: 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    color: "rgba(0, 0, 0, 0.4)"
                    opacity: 0.6
                    z: 1
                }

                Rectangle {
                    id: cardContent
                    width: parent.width - 42
                    height: 198
                    radius: 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    z: 2
                    color: aboutPage.c_surface
                    border.color: aboutPage.c_textPrimary
                    border.width: 1.5

                    Column {
                        anchors.fill: parent
                        anchors.margins: 24
                        spacing: 12

                        Label {
                            text: qsTr("Лицензия BSD-3-Clause")
                            font.pixelSize: 24
                            font.bold: true
                            color: aboutPage.c_textPrimary
                        }

                        Label {
                            text: qsTr("Copyright (c) 2024. All rights reserved.")
                            font.pixelSize: 14
                            color: aboutPage.c_textSecondary
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Label {
                            text: qsTr("Доступен исходный код по лицензии BSD-3-Clause")
                            font.pixelSize: 14
                            color: aboutPage.c_textSecondary
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }
                    }
                }
            }
        }

        VerticalScrollDecorator {}
    }

    BottomPlayerBar { id: bottomBar; anchors.bottom: parent.bottom; z: 1 }
}
