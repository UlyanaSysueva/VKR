import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: playlistsPage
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

    // Синхронизация палитры Silica (убираем синеву)
    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_surface : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    property int editingIndex: -1
    property bool menuOpen: false
    property int selectedPlaylistIndex: -1

    // Основной фон страницы
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    // Мягкое фоновое свечение сверху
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

    // Диммер для меню (с адаптивной прозрачностью)
    Rectangle {
        id: menuDimmer
        anchors.fill: parent
        color: "black"
        opacity: menuOpen ? (isDark ? 0.7 : 0.4) : 0.0
        z: 200
        visible: opacity > 0
        Behavior on opacity { FadeAnimation {} }
        MouseArea {
            anchors.fill: parent
            enabled: playlistsPage.menuOpen
            onClicked: playlistsPage.menuOpen = false
        }
    }

    SilicaListView {
        id: listView
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        clip: true
        spacing: 12
        model: playlistManager.playlistNames
        interactive: !menuOpen

        header: Item {
            width: listView.width
            height: 180
            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 8
                Label {
                    text: qsTr("Плейлисты")
                    font.pixelSize: 42
                    font.bold: true
                    color: c_textPrimary
                }
                Label {
                    text: qsTr("Ваши персональные подборки")
                    font.pixelSize: 18
                    color: c_accent
                }
            }
        }

        delegate: BackgroundItem {
            id: playlistItem
            height: 110
            width: listView.width
            highlightedColor: "transparent"

            property bool isEditing: index === editingIndex
            property var playlistIdData: playlistManager.playlistIds[index]

            Rectangle {
                id: cardContent
                width: parent.width - 40
                height: 100
                radius: 24
                anchors.centerIn: parent

                // Адаптивный цвет карточки
                color: {
                    if (playlistItem.highlighted) return isDark ? "#322620" : "#F5E9DE"
                    return isDark ? c_surface : "#FFFFFF"
                }

                border.width: 1
                border.color: isEditing ? c_accent : (playlistItem.highlighted ? Qt.rgba(165/255, 106/255, 58/255, 0.3) : (isDark ? "#15FFFFFF" : "#10000000"))

                // Тень для светлой темы
                layer.enabled: !isDark
                layer.effect: Qt.createQmlObject('import QtGraphicalEffects 1.0; DropShadow { samples: 15; color: "#10000000"; verticalOffset: 4 }', parent)

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (isEditing && !editField.activeFocus) {
                            // Клик вне поля ввода при редактировании - сохраняем и выходим
                            if (editField.text.trim() !== "" && editField.text !== playlistManager.playlistNames[index]) {
                                playlistManager.renamePlaylist(playlistManager.playlistIds[index], editField.text.trim());
                                toastMessage = qsTr("Имя плейлиста изменено")
                                toastTimer.restart()
                            }
                            editingIndex = -1
                        }
                    }
                }

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 30
                    anchors.rightMargin: 10

                    Label {
                        id: playlistLabel
                        text: playlistManager.playlistNames[index]
                        color: isEditing ? c_accent : c_textPrimary
                        font.pixelSize: 28
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !isEditing
                        elide: Text.ElideRight
                        anchors.left: parent.left
                        anchors.right: menuBtn.left
                        anchors.rightMargin: 10
                    }

                    TextField {
                        id: editField
                        visible: isEditing
                        anchors.left: parent.left
                        anchors.right: menuBtn.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: playlistManager.playlistNames[index]
                        color: c_textPrimary
                        font.pixelSize: 28
                        background: null
                        labelVisible: false
                        onVisibleChanged: if (visible) { forceActiveFocus(); selectAll(); }
                        onFocusChanged: {
                            if (!focus && visible) {
                                if (text.trim() !== "" && text !== playlistManager.playlistNames[index]) {
                                    var playlistId = playlistManager.playlistIds[index]
                                    playlistManager.renamePlaylist(playlistId, text.trim());
                                    toastMessage = qsTr("Имя плейлиста изменено")
                                    toastTimer.restart()
                                }
                                // Не сбрасываем editingIndex автоматически - пользователь может вернуть фокус
                            }
                        }
                        Keys.onReturnPressed: {
                            if (text.trim() !== "") {
                                var playlistId = playlistManager.playlistIds[index]
                                playlistManager.renamePlaylist(playlistId, text.trim());
                                toastMessage = qsTr("Имя плейлиста изменено")
                                toastTimer.restart()
                            }
                            editingIndex = -1
                        }
                        Keys.onEscapePressed: editingIndex = -1
                    }

                    IconButton {
                        id: menuBtn
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        icon.source: "image://theme/icon-m-more"
                        icon.color: playlistItem.highlighted ? c_textPrimary : c_accent
                        opacity: isEditing ? 0.0 : 1.0
                        onClicked: {
                            if (isEditing) {
                                // Если в режиме редактирования, сначала сохраняем
                                if (editField.text.trim() !== "" && editField.text !== playlistManager.playlistNames[index]) {
                                    playlistManager.renamePlaylist(playlistManager.playlistIds[index], editField.text.trim());
                                    toastMessage = qsTr("Имя плейлиста изменено")
                                    toastTimer.restart()
                                }
                                editingIndex = -1
                            }
                            selectedPlaylistIndex = index
                            menuOpen = true
                        }
                    }
                }
            }

            onClicked: {
                if (isEditing) {
                    // Если кликнули на плейлист в режиме редактирования, сохраняем и выходим
                    editingIndex = -1
                } else {
                    playlistManager.loadPlaylist(playlistManager.playlistIds[index]);
                    pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"))
                }
            }

            onDoubleClicked: {
                if (!isEditing) {
                    editingIndex = index
                }
            }
        }
        VerticalScrollDecorator { color: c_accent }
    }

    // --- КАСТОМНОЕ КОНТЕКСТНОЕ МЕНЮ (АДАПТИВНОЕ) ---
    Rectangle {
        id: customMenu
        width: parent.width
        height: menuColumn.height + 60
        z: 210
        y: menuOpen ? parent.height - height : parent.height
        color: isDark ? c_surface : "#FFFFFF"
        radius: 40

        // Тень для меню в светлой теме
        layer.enabled: !isDark
        layer.effect: Qt.createQmlObject('import QtGraphicalEffects 1.0; DropShadow { samples: 30; color: "#40000000"; verticalOffset: -10 }', parent)

        Rectangle {
            width: parent.width
            height: 40
            color: parent.color
            anchors.bottom: parent.bottom
        }

        Behavior on y {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }

        Column {
            id: menuColumn
            width: parent.width
            anchors.top: parent.top
            anchors.topMargin: 15

            Rectangle {
                width: 60; height: 5; radius: 2.5
                color: isDark ? "#30FFFFFF" : "#15000000"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Item { width: 1; height: 30 }

            BackgroundItem {
                width: parent.width; height: 100
                highlightedColor: Qt.rgba(c_accent.r, c_accent.g, c_accent.b, 0.1)
                Label {
                    text: qsTr("Изменить название")
                    anchors.centerIn: parent
                    color: parent.highlighted ? c_accent : c_textPrimary
                    font.pixelSize: Theme.fontSizeMedium
                }
                onClicked: {
                    editingIndex = selectedPlaylistIndex
                    menuOpen = false
                }
            }

            BackgroundItem {
                width: parent.width; height: 100
                highlightedColor: Qt.rgba(1, 0, 0, 0.05)
                Label {
                    text: qsTr("Удалить плейлист")
                    anchors.centerIn: parent
                    color: parent.highlighted ? "#FF4444" : (isDark ? "#BDAA99" : "#8B0000")
                    font.pixelSize: Theme.fontSizeMedium
                }
                onClicked: {
                    playlistManager.deletePlaylist(playlistManager.playlistIds[selectedPlaylistIndex]);
                    if (editingIndex === selectedPlaylistIndex) editingIndex = -1
                    menuOpen = false
                }
            }
            Item { width: parent.width; height: 20 }
        }
    }

    // Кнопка добавления (FAB)
    Rectangle {
        id: fab
        anchors.right: parent.right; anchors.rightMargin: 30
        anchors.bottom: bottomBar.top; anchors.bottomMargin: 30
        width: 70; height: 70; radius: 35
        color: c_accent; z: 100
        visible: !menuOpen

        IconButton {
            anchors.centerIn: parent
            icon.source: "image://theme/icon-m-add"
            icon.color: "white"
            onClicked: {
                // Генерируем уникальное имя плейлиста
                var baseName = qsTr("Новый плейлист")
                var newName = baseName
                var counter = 1
                
                // Проверяем существующие имена и генерируем уникальное
                while (playlistManager.playlistNames.indexOf(newName) >= 0) {
                    newName = baseName + " " + counter
                    counter++
                }
                
                var success = playlistManager.createPlaylist(newName)
                if (success) {
                    toastMessage = qsTr("Плейлист создан")
                    toastTimer.restart()
                } else {
                    toastMessage = qsTr("Не удалось создать плейлист")
                    toastTimer.restart()
                }
            }
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }
    Connections {
        target: playlistManager
        onPlaylistNamesChanged: {
            // Принудительная перезагрузка модели
            var oldModel = listView.model
            listView.model = null
            listView.model = oldModel
        }
    }

    // --- TOAST УВЕДОМЛЕНИЯ ---
    property string toastMessage: ""

    Rectangle {
        id: toastPopup
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: 20

        width: toastLabel.width + 80
        height: 75
        radius: 37.5

        color: isDark ? Qt.rgba(26/255, 20/255, 17/255, 0.95) : Qt.rgba(245/255, 233/255, 222/255, 0.95)
        border.color: c_accent
        border.width: 1

        opacity: toastMessage !== "" ? 1.0 : 0.0
        scale: toastMessage !== "" ? 1.0 : 0.8
        visible: opacity > 0

        Behavior on opacity { FadeAnimation {} }
        Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }

        Row {
            anchors.centerIn: parent
            spacing: 15

            Icon {
                source: "image://theme/icon-s-check"
                color: c_accent
                anchors.verticalCenter: parent.verticalCenter
            }

            Label {
                id: toastLabel
                text: toastMessage
                color: c_textPrimary
                font.pixelSize: Theme.fontSizeSmall
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Timer {
        id: toastTimer
        interval: 3000
        onTriggered: toastMessage = ""
    }
}
