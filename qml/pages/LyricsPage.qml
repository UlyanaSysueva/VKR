import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
    id: lyricsPage
    allowedOrientations: Orientation.All

    property var track: null
    property string savedLyrics: ""

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: track ? track.title : qsTr("Текст песни")
                description: track ? track.artist : ""
            }

            TextArea {
                id: lyricsArea
                anchors.left: parent.left
                anchors.leftMargin: Theme.paddingLarge
                anchors.right: parent.right
                anchors.rightMargin: Theme.paddingLarge
                height: Math.max(implicitHeight, lyricsPage.height - column.y - Theme.paddingLarge * 4)
                placeholderText: qsTr("Вставьте текст песни здесь...")
                label: qsTr("Текст")

                Component.onCompleted: {
                    if (track && track.trackId) {
                        savedLyrics = playlistManager.getLyrics(track.trackId)
                        if (savedLyrics !== "") {
                            lyricsArea.text = savedLyrics
                        }
                    }
                }

                onTextChanged: {
                    if (track && track.trackId && lyricsArea.text !== savedLyrics) {
                        saveTimer.restart()
                    }
                }
            }
        }

        VerticalScrollDecorator {}
    }

    Timer {
        id: saveTimer
        interval: 1000
        running: false
        repeat: false
        onTriggered: {
            if (track && track.trackId) {
                playlistManager.saveLyrics(track.trackId, lyricsArea.text)
                savedLyrics = lyricsArea.text
                console.log("Lyrics saved for track:", track.trackId)
            }
        }
    }

    BottomPlayerBar {
        id: bottomBar
        anchors.bottom: parent.bottom
    }
}
