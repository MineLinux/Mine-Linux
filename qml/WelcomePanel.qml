import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    id: root
    property var preferences
    signal finished()
    Rectangle { anchors.fill: parent; color: "#172120" }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14
        Text { text: "MINE WELCOME"; color: "#91c83e"; font.pixelSize: 11; font.bold: true; font.letterSpacing: 2 }
        Text { text: "Your world, your way."; color: "#eff4e9"; font.pixelSize: 27; font.bold: true }
        Text {
            text: "A quick first-run orientation. You can revisit these choices in Mine Settings."
            color: "#aab9ad"; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true
        }
        Repeater {
            model: [
                {step: "01", title: "Language and input", body: "Choose your locale and keyboard layout in your system regional settings."},
                {step: "02", title: "Network and devices", body: "Connect through NetworkManager. Audio, Bluetooth and display status are available from Quick Settings."},
                {step: "03", title: "Local account and privacy", body: "Use the local account created by your installer. Online accounts and cloud sync remain optional."},
                {step: "04", title: "Accessibility and updates", body: "Set scale, contrast and reduced motion in Mine Settings. Review updates before applying them."}
            ]
            delegate: Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 58
                color: "#23312d"; radius: 5
                Row {
                    anchors.fill: parent; anchors.margins: 10; spacing: 12
                    Text { text: modelData.step; color: "#91c83e"; font.pixelSize: 14; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 48
                        spacing: 3
                        Text { text: modelData.title; color: "#e8f0df"; font.pixelSize: 12; font.bold: true }
                        Text { text: modelData.body; color: "#9aaba0"; font.pixelSize: 10; wrapMode: Text.WordWrap; width: parent.width }
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "This guide does not create users or modify system services."
                color: "#84958a"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true
            }
            Button {
                text: "Enter desktop"
                onClicked: { root.preferences.firstRunComplete = true; root.finished() }
            }
        }
    }
}
