import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

Rectangle {
    id: root
    color: "#f016222d"
    radius: 14
    border.color: "#7893a7"
    border.width: 1

    signal closeRequested()

    Settings {
        id: noteStorage
        category: "MineNotes"
        property string content: ""
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "MINE NOTES"
                color: "white"
                font.pixelSize: 22
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Label { text: "SAVED LOCALLY"; color: "#8fb7a2"; font.pixelSize: 10; font.letterSpacing: 1.2 }
            ToolButton { text: "×"; onClicked: root.closeRequested() }
        }

        Label {
            Layout.fillWidth: true
            text: "Your notes stay on this device. Cloud sync is not enabled."
            color: "#b9cbd7"
            wrapMode: Text.WordWrap
        }

        TextArea {
            id: editor
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: noteStorage.content
            placeholderText: "Write something…"
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            color: "#f2f6f8"
            font.pixelSize: 15
            background: Rectangle {
                color: "#a50b141c"
                radius: 8
                border.color: "#52697b"
            }
            onTextChanged: noteStorage.content = text
        }

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: editor.text.length + " characters"
                color: "#8fa4b2"
                font.pixelSize: 11
            }
            Item { Layout.fillWidth: true }
            Button {
                text: "Clear note"
                enabled: editor.text.length > 0
                onClicked: editor.clear()
            }
        }
    }
}
