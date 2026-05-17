import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: mainPage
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
            GradientStop { position: 0.0; color: mainPage.c_bgTopLeft }
            GradientStop { position: 1.0; color: mainPage.c_bgBottomRight }
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column
            width: parent.width
            anchors.top: parent.top
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Хаюшкиии))) Надеюсь, ты жив(а)?")
            }

            Item {
                width: parent.width
                height: 200

                Rectangle {
                    id: shadowEffect
                    width: parent.width - 40
                    height: 180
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
                    height: 178
                    radius: 24
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    z: 2
                    color: c_surface
                    border.color: c_textPrimary
                    border.width: 1.5

                    Column {
                        anchors.centerIn: parent
                        spacing: Theme.paddingMedium

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Добро пожаловать в MAurora!")
                            font.pixelSize: 32
                            font.bold: true
                            color: c_textPrimary
                        }

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Твоя музыка — твои правила")
                            font.pixelSize: 18
                            color: c_textSecondary
                        }

                        IconButton {
                            anchors.horizontalCenter: parent.horizontalCenter
                            icon.source: "image://theme/icon-m-play"
                            icon.palette.primaryColor: c_accent
                            width: Theme.iconSizeExtraLarge
                            height: Theme.iconSizeExtraLarge
                            onClicked: pageStack.push(Qt.resolvedUrl("LibraryPage.qml"))
                        }
                    }
                }
            }
        }

        VerticalScrollDecorator {}
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
    }
}
