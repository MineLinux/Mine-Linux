import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    id: root
    property string appName: "Application"
    property string description: ""
    property string actionLabel: "Launch application"
    property var launchAction
    property string message: "The desktop hands off to an installed native application; it does not embed a simulated terminal or file manager."
    Rectangle { anchors.fill: parent; color: "#172120" }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 22; spacing: 12
        Text { text: root.appName.toUpperCase(); color: "#91c83e"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
        Text { text: root.description; color: "#dce6dc"; font.pixelSize: 14; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        Button {
            text: root.actionLabel
            onClicked: {
                const ok = root.launchAction()
                root.message = ok ? "Launch request sent." : "No supported application was found. Install a compatible app and try again."
            }
        }
        Text { text: root.message; color: "#d6a84d"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        Item { Layout.fillHeight: true }
    }
}
