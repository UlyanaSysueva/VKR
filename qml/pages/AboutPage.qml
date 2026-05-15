import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

Page {
 objectName: "aboutPage"
 allowedOrientations: Orientation.All

 SilicaFlickable {
 objectName: "flickable"
 anchors.fill: parent
 contentHeight: layout.height + Theme.paddingLarge + Theme.itemSizeLarge

 Column {
 id: layout
 objectName: "layout"
 width: parent.width

 PageHeader {
 objectName: "pageHeader"
 title: qsTr("О приложении")
 }

 Label {
 objectName: "descriptionText"
 anchors { left: parent.left; right: parent.right; margins: Theme.horizontalPageMargin }
 color: palette.highlightColor
 font.pixelSize: Theme.fontSizeSmall
 textFormat: Text.RichText
 wrapMode: Text.WordWrap
 text: qsTr("#descriptionText")
 }

 SectionHeader {
 objectName: "licenseHeader"
 text: qsTr("Лицензия BSD-3-Clause")
 }

 Label {
 objectName: "licenseText"
 anchors { left: parent.left; right: parent.right; margins: Theme.horizontalPageMargin }
 color: palette.highlightColor
 font.pixelSize: Theme.fontSizeSmall
 textFormat: Text.RichText
 wrapMode: Text.WordWrap
 text: qsTr("#licenseText")
 }
 }
 }

 BottomPlayerBar {
 id: bottomBar
 anchors.bottom: parent.bottom
 z:1
 }
}
