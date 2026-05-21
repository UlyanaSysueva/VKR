import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: homeTabRoot
    width: parent.width
    // Передаем реальную высоту контента родителю для корректного Flickable
    height: contentColumn.height + 40

    signal navigateToPage(string pageUrl, var params)

    readonly property color c_textPrimary: appWindow.c_textPrimary
    readonly property color c_textSecondary: appWindow.c_textSecondary
    readonly property color c_accent: appWindow.c_accent
    readonly property color c_cardTop: appWindow.c_cardTop
    readonly property bool isDark: appWindow.isDark

    Column {
        id: contentColumn
        width: parent.width
        spacing: 38

        // --- ЗАГОЛОВОК ---
        Item {
            width: parent.width
            height: 120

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
                spacing: 6
                Label { text: qsTr("Обзор"); font.pixelSize: 48; font.bold: true; color: c_textPrimary }
                Label { text: qsTr("Открывайте для себя новую музыку"); font.pixelSize: 20; color: c_textSecondary }
            }
        }

        // Блок "Похожие треки"
        BackgroundItem {
            id: similarButton
            width: parent.width - 68
            height: 120
            anchors.horizontalCenter: parent.horizontalCenter
            highlightedColor: "transparent"
            enabled: player && player.currentTitle !== ""

            Rectangle {
                anchors.fill: parent
                radius: 28
                color: similarButton.enabled ? (similarButton.highlighted ? appWindow.c_accentSoft : c_cardTop) : Qt.rgba(0,0,0,0.05)
                border.width: isDark ? 1 : 0
                border.color: Qt.rgba(255,255,255,0.05)

                Row {
                    anchors.centerIn: parent
                    spacing: 16
                    Icon {
                        source: "image://theme/icon-m-shuffle"
                        width: 52; height: 52
                        color: similarButton.enabled ? c_accent : c_textSecondary
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Label {
                            text: qsTr("Похожие треки")
                            font.pixelSize: 26; font.bold: true
                            color: similarButton.enabled ? c_textPrimary : c_textSecondary
                        }
                        Label {
                            text: similarButton.enabled ? qsTr("На основе: ") + player.currentTitle : qsTr("Включите трек для подбора")
                            font.pixelSize: 16; color: c_textSecondary
                            width: homeTabRoot.width - 200; elide: Text.ElideRight
                        }
                    }
                }
            }
            onClicked: homeTabRoot.navigateToPage("JamendoSimilarPage.qml", { "trackId": player.currentTrackId, "trackTitle": player.currentTitle })
        }

        // РАЗДЕЛ: ПОПУЛЯРНЫЕ ЖАНРЫ
        Column {
            width: parent.width
            spacing: 16

            Label { x: 34; text: qsTr("Популярные жанры"); font.pixelSize: 28; font.bold: true; color: c_textPrimary }

            Flickable {
                width: parent.width
                height: 240
                contentWidth: genreRow.width + 68
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Row {
                    id: genreRow
                    x: 34
                    spacing: 20

                    Repeater {
                        model: [
                            { name: "Рок", tag: "rock", img: "../icons/genres/rock1.png" },
                            { name: "Поп", tag: "pop", img: "../icons/genres/pop1.png" },
                            { name: "Электроника", tag: "electronic", img: "../icons/genres/electronic1.png" },
                            { name: "Хип-хоп", tag: "hiphop", img: "../icons/genres/hip-hop1.png" },
                            { name: "Джаз", tag: "jazz", img: "../icons/genres/jazz1.png" },
                            { name: "Классика", tag: "classical", img: "../icons/genres/classical1.png" },
                            { name: "Металл", tag: "metal", img: "../icons/genres/metal1.png" },
                            { name: "Эмбиент", tag: "ambient", img: "../icons/genres/ambient1.png" },
                            { name: "Инди", tag: "indie", img: "../icons/genres/indie1.png" },
                            { name: "Фолк", tag: "folk", img: "../icons/genres/folk1.png" }
                        ]

                        delegate: BackgroundItem {
                            id: genreItem
                            width: 260; height: 240
                            highlightedColor: "transparent"

                            Rectangle {
                                anchors.fill: parent
                                radius: 24
                                color: c_cardImgTop
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: modelData.img ? Qt.resolvedUrl(modelData.img) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    opacity: genreItem.highlighted ? 0.6 : 0.85
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 24
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.rgba(0,0,0,0.2) }
                                        GradientStop { position: 1.0; color: Qt.rgba(0,0,0,0.5) }
                                    }
                                }

                                Label {
                                    anchors.centerIn: parent
                                    text: modelData.name
                                    font.pixelSize: Theme.fontSizeMedium; font.bold: true
                                    color: "#FFFFFF"
                                    style: Text.Outline; styleColor: Qt.rgba(0,0,0,0.3)
                                }
                                border.width: genreItem.highlighted ? 3 : 0
                                border.color: c_accent
                            }
                            onClicked: homeTabRoot.navigateToPage("JamendoFilterPage.qml", { "filterType": "tags", "filterValue": modelData.tag, "title": modelData.name })
                        }
                    }
                    Item { width: 14; height: 1 }
                }
            }
        }

        // --- ДИНАМИЧЕСКИЕ СЕКЦИИ ---
        Component.onCompleted: {
            function createSection(title, dataArray) {
                var component = Qt.createQmlObject('
                    import QtQuick 2.0
                    import Sailfish.Silica 1.0
                    Column {
                        width: parent.width
                        spacing: 16
                        Label { x: 34; text: "' + title + '"; font.pixelSize: 28; font.bold: true; color: c_textPrimary }
                        Flickable {
                            width: parent.width; height: 240
                            contentWidth: row.width + 70
                            flickableDirection: Flickable.HorizontalFlick
                            clip: true
                            Row {
                                id: row; x: 34; spacing: 20
                                Repeater {
                                    model: ' + JSON.stringify(dataArray) + '
                                    delegate: BackgroundItem {
                                        width: 240; height: 240
                                        Rectangle {
                                            anchors.fill: parent; radius: 24
                                            color: c_cardImgTop
                                            clip: true

                                            Image {
                                                anchors.fill: parent
                                                source: modelData.img ? Qt.resolvedUrl(modelData.img) : ""
                                                fillMode: Image.PreserveAspectCrop
                                                opacity: highlighted ? 0.6 : 0.85
                                            }
                                            Rectangle {
                                                anchors.fill: parent
                                                radius: 24
                                                gradient: Gradient {
                                                    GradientStop { position: 0.0; color: Qt.rgba(0,0,0,0.2) }
                                                    GradientStop { position: 1.0; color: Qt.rgba(0,0,0,0.5) }
                                                }
                                            }
                                            Label {
                                                anchors.centerIn: parent
                                                text: modelData.name
                                                font.pixelSize: Theme.fontSizeMedium; font.bold: true
                                                color: "#FFFFFF"
                                                horizontalAlignment: Text.AlignHCenter
                                                wrapMode: Text.WordWrap
                                                width: parent.width - 20
                                            }
                                            border.width: highlighted ? 3 : 0
                                            border.color: c_accent
                                        }
                                        onClicked: {
                                            var val = (modelData.tag || "") + "|" + (modelData.country || "");
                                            homeTabRoot.navigateToPage("JamendoFilterPage.qml", { "filterType": "tags", "filterValue": val, "title": modelData.name })
                                        }
                                    }
                                }
                            }
                        }
                    }
                ', contentColumn);
            }

            createSection(qsTr("Настроение"), [
                {name: "Релакс", tag: "chillout", img: "../icons/genres/chillout.png"},
                {name: "Энергия", tag: "upbeat,energy", img: "../icons/genres/energy.png"},
                {name: "Для работы", tag: "ambient,lofi", img: "../icons/genres/lofi.png"},
                {name: "Вдохновение", tag: "inspiring", img: "../icons/genres/inspiring.png"},
                {name: "Кинематограф", tag: "cinematic,orchestral", img: "../icons/genres/cinematic.png"}
            ]);

            createSection(qsTr("Язык и Страна"), [
                { name: "Английский", tag: "english", country: "USA", img: "../icons/genres/english.png" },
                { name: "Русский", tag: "russian", country: "RUS", img: "../icons/genres/russian.png" },
                { name: "Японский", tag: "japanese", country: "JAP", img: "../icons/genres/japanese.png" },
                { name: "Инструментал", tag: "instrumental", img: "../icons/genres/instrumental.png" },
                { name: "Вокал", tag: "vocal", img: "../icons/genres/vocal.png" }
            ]);

            createSection(qsTr("Стиль и Эпоха"), [
                {name: "Винтаж", tag: "vintage,retro", img: "../icons/genres/vintage.png"},
                {name: "Акустика", tag: "acoustic", img: "../icons/genres/acoustic.png"},
                {name: "Латина", tag: "latin,salsa", img: "../icons/genres/latin.png"},
                {name: "Электро", tag: "electronic,techno", img: "../icons/genres/techno.png"},
                {name: "Авангард", tag: "avant-garde", img: "../icons/genres/avant-garde.png"}
            ]);
        }
    }
}
