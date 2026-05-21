import QtQuick 2.0
import Sailfish.Silica 1.0

ApplicationWindow {
    id: appWindow
    objectName: "applicationWindow"
    initialPage: Qt.resolvedUrl("pages/LibraryPage.qml")
    cover: Qt.resolvedUrl("cover/DefaultCoverPage.qml")
    allowedOrientations: defaultAllowedOrientations

    property bool isDark: true

    readonly property color c_bgTop: isDark ? "#261A14" : "#F6EADF"
    readonly property color c_bgBottom: isDark ? "#0F0B09" : "#E8D8CA"
    readonly property color c_cardTop: isDark ? "#2B211C" : "#FFFFFF"
    readonly property color c_cardImgTop: isDark ? "#FFFFFF" : "#C58B56"
    readonly property color c_cardBottom: isDark ? "#171210" : "#F9F4EF"
    readonly property color c_accent: "#A56A3A"
    readonly property color c_accentSoft: isDark ? "#C58B56" : "#8E5A30"
    readonly property color c_textPrimary: isDark ? "#F6EADF" : "#261A14"
    readonly property color c_textSecondary: isDark ? "#BDAA99" : "#5E4B3E"
}

