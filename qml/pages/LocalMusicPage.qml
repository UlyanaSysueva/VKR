import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: localMusicPage
    allowedOrientations: Orientation.All

    property bool isDark: appWindow.isDark

    // Состояния страницы: "tracks", "artists", "albums"
    property string currentMode: "tracks"
    property string searchString: ""

    readonly property color c_bgTop: appWindow.c_bgTop
    readonly property color c_bgBottom: appWindow.c_bgBottom
    readonly property color c_surface: appWindow.c_cardTop
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_divider: isDark ? "#2E231D" : "#E8D8CA"

    palette {
        highlightColor: c_accent
        highlightBackgroundColor: isDark ? c_surface : "#FFFFFF"
        primaryColor: c_textPrimary
    }

    property var currentTrackId: player ? (player.currentTrackId || "") : ""

    // Фон
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: c_bgTop }
            GradientStop { position: 1.0; color: c_bgBottom }
        }
    }

    Rectangle {
        width: parent.width * 1.2
        height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -width * 0.45
        radius: width / 2
        color: c_accent
        opacity: isDark ? 0.08 : 0.12
        smooth: true
    }
    Item {
        id: headerBlock
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 280

        MouseArea {
            anchors.fill: parent
            propagateComposedEvents: true
            onClicked: {
                if (mouse.y < searchContainer.y || mouse.y > (navigationMenu.y + navigationMenu.height)) {
                    searchField.focus = false
                } else {
                    mouse.accepted = false
                }
            }
        }

        // Заголовок
        Column {
            id: titleColumn
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.top: parent.top
            anchors.topMargin: 24
            spacing: 8
            Label {
                text: qsTr("Локальные файлы")
                font.pixelSize: 42
                font.bold: true
                color: c_textPrimary
            }
            Label {
                text: localTracksModel.count > 0
                       ? qsTr("Треков в коллекции: %1").arg(localTracksModel.count)
                       : qsTr("Поиск музыки...")
                font.pixelSize: 18
                color: c_accent
            }
        }

        // Поле поиска (Оформление Jamendo)
        Rectangle {
            id: searchContainer
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.top: titleColumn.bottom
            anchors.topMargin: 24
            height: 80
            radius: 20
            color: isDark ? c_surface : "#F5E9DE"
            border.width: 1
            border.color: searchField.activeFocus ? c_accent : c_divider
            layer.enabled: !isDark
            layer.effect: Qt.createQmlObject("import QtGraphicalEffects 1.0; DropShadow { blur: 15; color: '#10000000'; verticalOffset: 4 }", parent)

            TextField {
                id: searchField
                width: parent.width
                height: 70
                anchors.centerIn: parent
                textLeftMargin: 30
                textRightMargin: 30
                placeholderText: qsTr("Поиск...")
                color: c_textPrimary
                placeholderColor: c_textSecondary
                font.pixelSize: Theme.fontSizeMedium
                background: null
                labelVisible: false

                focusOutBehavior: FocusBehavior.KeepFocus
                EnterKey.enabled: true
                EnterKey.onClicked: searchField.focus = false

                onTextChanged: {
                    var trimmed = text.trim()
                    if (searchString !== trimmed) {
                        searchString = trimmed
                    }
                }
            }
        }

        // Горизонтальное меню
        Row {
            id: navigationMenu
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.top: searchContainer.bottom
            anchors.topMargin: 20
            spacing: 0
            height: 56

            Repeater {
                id: menuRepeater
                model: [
                    { id: "tracks", label: qsTr("Композиции")},
                    { id: "artists", label: qsTr("Исполнители")},
                    { id: "albums", label: qsTr("Альбомы")}
                ]

                delegate: BackgroundItem {
                    id: tabItem
                    width: parent.width / 3
                    height: parent.height
                    highlightedColor: "transparent"

                    Label {
                        id: menuLabel
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: currentMode === modelData.id
                        color: currentMode === modelData.id ? c_accent : c_textSecondary
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    onClicked: currentMode = modelData.id
                }
            }
        }

        Rectangle {
            id: underline
            height: 3
            radius: 2
            color: c_accent
            anchors.top: navigationMenu.bottom
            anchors.topMargin: -4

            property int activeIndex: currentMode === "tracks" ? 0 : (currentMode === "artists" ? 1 : 2)
            width: navigationMenu.width / 3
            x: navigationMenu.x + (activeIndex * width)

            Behavior on x {
                NumberAnimation { duration: 250; easing.type: Easing.OutQuad }
            }
        }
    }

    SilicaListView {
        id: listView
        anchors.top: headerBlock.bottom
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomBar.top
        model: filteredModel
        clip: true
        spacing: 12
        interactive: true

        ViewPlaceholder {
            enabled: localTracksModel.count === 0 && !localMusic.scanning
            text: qsTr("Локальные треки не найдены")
        }

        ViewPlaceholder {
            enabled: filteredModel.count === 0 && localTracksModel.count > 0 && searchString !== ""
            text: qsTr("Ничего не найдено по запросу \"%1\"").arg(searchString)
        }

        delegate: Loader {
            id: delegateLoader
            width: listView.width
            sourceComponent: currentMode === "tracks" ? trackComp : groupComp

            onLoaded: {
                var itemData = listView.model.get(index)
                if (!itemData) return
                if (currentMode === "tracks") {
                    item.itemData = {
                        "trackId": itemData.trackId || "",
                        "title": itemData.title|| "Unknown",
                        "artist": itemData.artist|| "Unknown",
                        "album": itemData.album || "",
                        "url": itemData.url || "",
                        "coverUrl": itemData.coverUrl|| "",
                        "duration": itemData.duration|| 0,
                        "source": itemData.source || "local"
                    }
                    item.itemIndex = index
                } else {
                    item.groupName = itemData.groupName || ""
                    item.trackCount = itemData.trackCount|| 0
                }
            }
        }
        VerticalScrollDecorator { color: c_accent }
    }
    // --- КОМПОНЕНТЫ ---

    Component {
        id: trackComp
        TrackDelegate {
            property var itemData: ({})
            property int itemIndex: -1

            track: itemData
            isPlaying: track &&
                       currentTrackId === track.trackId &&
                       player.isPlaying

            onClicked: playThisTrack(itemIndex)

            onPlayClicked: {
                if (player.currentTrackId === track.trackId && player.isPlaying) {
                    player.pause()
                } else {
                    playThisTrack(itemIndex)
                }
            }

            onAddToPlaylistClicked: pageStack.push(Qt.resolvedUrl("../components/PlaylistPickerDialog.qml"), { "track": track })
            onInfoClicked: pageStack.push(Qt.resolvedUrl("../components/TrackInfoDialog.qml"), { "track": track })
            onDeleteClicked: if (localMusic.deleteLocalTrack(track.trackId)) reloadModel()
            onLyricsClicked: pageStack.push(Qt.resolvedUrl("LyricsPage.qml"), { "track": track })
            onRecommendationsClicked: pageStack.push(Qt.resolvedUrl("RecommendationsPage.qml"), { "currentTrack": track })
        }
    }

    Component {
        id: groupComp
        BackgroundItem {
            id: groupItem
            height: Theme.itemSizeMedium
            property string groupName: ""
            property int trackCount: 0

            Row {
                anchors.fill: parent; anchors.leftMargin: 24; spacing: 20
                Rectangle {
                    width: 60; height: 60; radius: 30; color: c_accent; opacity: 0.2
                    anchors.verticalCenter: parent.verticalCenter
                    Icon {
                        source: currentMode === "artists" ? "image://theme/icon-m-user" : "image://theme/icon-m-music"
                        anchors.centerIn: parent; color: c_accent
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        text: groupItem.groupName
                        color: groupItem.highlighted ? c_accent : c_textPrimary
                        font.pixelSize: Theme.fontSizeMedium
                    }
                    Label {
                        text: qsTr("Треков: %1").arg(groupItem.trackCount)
                        color: c_textSecondary; font.pixelSize: Theme.fontSizeTiny
                    }
                }
            }
            onClicked: {
                pageStack.push(Qt.resolvedUrl("CategoryTracksPage.qml"), {
                    "categoryName": groupItem.groupName,
                    "categoryType": currentMode === "artists" ? "artist" : "album",
                    "fullLibraryModel": localTracksModel
                })
            }
        }
    }

    // --- МОДЕЛИ И ЛОГИКА ---

    ListModel { id: localTracksModel }
    ListModel { id: filteredModel }

    function reloadModel() {
        filteredModel.clear()
        var data;
        if (currentMode === "tracks") {
            data = localMusic.getFilteredTracks(searchString);
            for (var i = 0; i < data.length; i++) {
                // Извлекаем данные как объект
                var t = data[i];
                filteredModel.append({
                    // Важно: если t["title"] не работает, используем прямую проверку
                    "trackId": t.trackId ? t.trackId : "",
                    "title": t.title ? t.title : "Unknown",
                    "artist": t.artist ? t.artist : "Unknown",
                    "album": t.album ? t.album : "",
                    "url": t.url ? t.url : "",
                    "coverUrl": t.coverUrl ? t.coverUrl : "",
                    "duration": t.duration ? t.duration : 0,
                    "source": t.source ? t.source : "local"
                });
            }
        } else {
            data = localMusic.getGroupedData(currentMode, searchString);
            for (var j = 0; j < data.length; j++) {
                var g = data[j];
                filteredModel.append({
                    "groupName": g.groupName || "",
                    "trackCount": g.trackCount || 0
                });
            }
        }
    }

    onCurrentModeChanged: reloadModel()
    onSearchStringChanged: reloadModel()

    function playThisTrack(targetIndex) {
        var queue = []
        for (var i = 0; i < filteredModel.count; i++) {
            var item = filteredModel.get(i)
            queue.push({
                "trackId": item.trackId,
                "title": item.title,
                "artist": item.artist,
                "album": item.album,
                "url": item.url,
                "coverUrl": item.coverUrl || "",
                "duration": item.duration || 0,
                "source": item.source || "local"
            })
        }
        player.setQueue(queue)
        player.playTrackAt(targetIndex)
    }

    Connections {
        target: localMusic
        onScanFinished: {
            localTracksModel.clear()
            // Явное преобразование каждого элемента перед добавлением
            for (var i = 0; i < tracks.length; i++) {
                var t = tracks[i];
                localTracksModel.append({
                    "trackId": t.trackId || "",
                    "title": t.title || "Unknown",
                    "artist": t.artist || "Unknown",
                    "album": t.album || "",
                    "url": t.url || "",
                    "coverUrl": t.coverUrl || "",
                    "duration": t.duration || 0,
                    "source": t.source || "local"
                })
            }
            reloadModel()
        }
    }

    Component.onCompleted: {
        var existing = localMusic.getLocalTracks()
        if (existing.length > 0) {
            for (var i = 0; i < existing.length; i++) localTracksModel.append(existing[i])
            reloadModel()
        } else {
            localMusic.scanMusicFolders()
        }
    }

    // Плеер в самом низу
    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
        z: 10
    }

    BusyIndicator {
        anchors.centerIn: parent; running: localMusic.scanning; color: c_accent
    }
}
