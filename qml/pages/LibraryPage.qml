import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: libraryPage
    allowedOrientations: Orientation.All

    readonly property bool isDark: appWindow.isDark
    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property color c_cardBottom: appWindow.c_cardBottom
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_accentSoft: appWindow.c_accentSoft
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary

    // Текущая активная вкладка: 0 - Главная, 1 - Медиатека
    property int currentTab: 0

    palette {
        highlightColor: c_accent
        highlightBackgroundColor: c_accent
        primaryColor: c_textPrimary
    }

    // Глубокий градиентный фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Мягкое фоновое свечение плеера
    Rectangle {
        width: parent.width * 1.6; height: width
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        color: c_accent
        opacity: isDark ? 0.07 : 0.12
        smooth: true
    }

    // ФИКС: Обернули Loader Главной страницы в стабильный SilicaFlickable контейнер
    SilicaFlickable {
        id: mainTabScrollArea
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        clip: true
        visible: currentTab === 0

        // Перенимаем высоту из динамически загружаемого айтема
        contentHeight: tabLoader.item ? tabLoader.item.height : parent.height

        Loader {
            id: tabLoader
            width: parent.width
            source: currentTab === 0 ? Qt.resolvedUrl("HomeTab.qml") : ""

            onLoaded: {
                if (currentTab === 0 && item) {
                    item.navigateToPage.connect(function(pageUrl, params) {
                        pageStack.push(Qt.resolvedUrl(pageUrl), params)
                    })
                }
            }
        }

        VerticalScrollDecorator { color: c_accent }
    }

    // Загрузчик для Медиатеки (использует встроенный в компонент SilicaListView)
    Loader {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        visible: currentTab === 1
        sourceComponent: currentTab === 1 ? libraryTabComponent : null
    }

    // --- КОМПОНЕНТ МЕДИАТЕКИ ---
    Component {
        id: libraryTabComponent
        SilicaListView {
            id: listView
            anchors.fill: parent
            spacing: 20
            clip: true

            header: Item {
                width: listView.width
                height: 180

                IconButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    icon.source: isDark ? Qt.resolvedUrl("../icons/icon-m-sun.svg") : Qt.resolvedUrl("../icons/icon-m-moon.svg")
                    icon.color: down ? c_textPrimary : c_accent
                    onClicked: appWindow.isDark = !appWindow.isDark
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 34
                    anchors.top: parent.top
                    anchors.topMargin: 24
                    spacing: 8
                    Label {
                        text: qsTr("Медиатека")
                        font.pixelSize: 48
                        font.bold: true
                        color: c_textPrimary
                    }
                    Label {
                        text: qsTr("Ваша музыкальная коллекция")
                        font.pixelSize: 20
                        color: c_textSecondary
                    }
                }
            }

            model: ListModel {
                ListElement { name: "Локальные файлы"; desc: "Музыка на устройстве"; icon: "image://theme/icon-m-folder"; page: "LocalMusicPage" }
                ListElement { name: "Библиотека"; desc: "Свободная музыка"; icon: "image://theme/icon-m-cloud"; page: "JamendoPage" }
                ListElement { name: "Плейлисты"; desc: "Ваши подборки"; icon: "image://theme/icon-m-list"; page: "PlaylistsPage" }
                ListElement { name: "Сохранённые треки"; desc: "Быстрый доступ"; icon: "image://theme/icon-m-favorite"; page: "SavedTracksPage" }
            }

            delegate: BackgroundItem {
                id: delegateItem
                width: listView.width
                height: 146
                highlightedColor: "transparent"

                Rectangle {
                    anchors.fill: cardContainer
                    anchors.topMargin: 4
                    radius: 32
                    color: Qt.rgba(0, 0, 0, 0.1)
                    visible: !isDark
                }

                Rectangle {
                    id: cardContainer
                    width: parent.width - 40
                    height: 128
                    anchors.centerIn: parent
                    radius: 32
                    color: isDark ? "transparent" : "#FFFFFF"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: delegateItem.highlighted ? (isDark ? "#45342A" : "#F0F0F0") : c_cardTop }
                        GradientStop { position: 1.0; color: delegateItem.highlighted ? (isDark ? "#2A1E18" : "#E8D8CA") : c_cardBottom }
                    }
                    border.width: isDark ? 1 : 0
                    border.color: delegateItem.highlighted ? c_accent : Qt.rgba(255, 255, 255, 0.06)

                    Item {
                        anchors.fill: parent
                        Rectangle {
                            id: iconBackground
                            width: 80; height: 80; radius: 26
                            anchors.left: parent.left; anchors.leftMargin: 24
                            anchors.verticalCenter: parent.verticalCenter
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: isDark ? "#3D2D24" : "#F6EADF" }
                                GradientStop { position: 1.0; color: isDark ? "#251B15" : "#E8D8CA" }
                            }
                            Icon {
                                anchors.centerIn: parent
                                width: 52; height: 52
                                source: model.icon
                                color: delegateItem.highlighted ? c_textPrimary : c_accentSoft
                            }
                        }

                        Column {
                            anchors.left: iconBackground.right; anchors.leftMargin: 24
                            anchors.right: chevron.left; anchors.rightMargin: 16
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            Label { width: parent.width; text: model.name; font.pixelSize: 30; font.bold: true; color: c_textPrimary }
                            Label { width: parent.width; text: model.desc; font.pixelSize: 18; color: delegateItem.highlighted ? c_textPrimary : c_textSecondary }
                        }

                        Rectangle {
                            id: chevron
                            width: 80; height: 80; radius: 26
                            anchors.right: parent.right; anchors.rightMargin: 24
                            anchors.verticalCenter: parent.verticalCenter
                            color: isDark ? Qt.rgba(0, 0, 0, 0.2) : Qt.rgba(0, 0, 0, 0.05)
                            border.width: isDark ? 1 : 0
                            border.color: delegateItem.highlighted ? c_accent : "#15FFFFFF"
                            Icon { anchors.centerIn: parent; source: "image://theme/icon-m-right"; width: 52; height: 52; color: delegateItem.highlighted ? c_accent : c_textSecondary }
                        }
                    }
                }

                onClicked: {
                    pageStack.push(Qt.resolvedUrl(model.page + ".qml"))
                }
            }
            VerticalScrollDecorator { color: c_accent }
        }
    }

    // ПЛЕЕР: Закреплен жестко над навигационной панелью табов
    BottomPlayerBar {
        id: bottomBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: navigationTabBar.top
        z: 20
    }

    // НИЖНЯЯ НАВИГАЦИОННАЯ ПАНЕЛЬ ТАБОВ
    Rectangle {
        id: navigationTabBar
        anchors.bottom: parent.bottom
        width: parent.width
        height: 110
        color: isDark ? "#17110E" : "#F5EBE0"
        border.width: isDark ? 1 : 0
        border.color: Qt.rgba(255, 255, 255, 0.05)
        z: 20

        Row {
            anchors.fill: parent

            // Таб 1: Главная
            BackgroundItem {
                width: parent.width / 2
                height: parent.height
                highlightedColor: "transparent"
                onClicked: currentTab = 0

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: "image://theme/icon-m-home"
                        width: 48; height: 48
                        color: currentTab === 0 ? c_accent : c_textSecondary
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("Главная")
                        font.pixelSize: 16
                        font.bold: currentTab === 0
                        color: currentTab === 0 ? c_accent : c_textSecondary
                    }
                }
            }

            // Таб 2: Медиатека
            BackgroundItem {
                width: parent.width / 2
                height: parent.height
                highlightedColor: "transparent"
                onClicked: currentTab = 1

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: "image://theme/icon-m-music"
                        width: 48; height: 48
                        color: currentTab === 1 ? c_accent : c_textSecondary
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("Медиатека")
                        font.pixelSize: 16
                        font.bold: currentTab === 1
                        color: currentTab === 1 ? c_accent : c_textSecondary
                    }
                }
            }
        }
    }
}
