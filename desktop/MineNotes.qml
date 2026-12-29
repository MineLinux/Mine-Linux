import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

Rectangle {
    id: root
    required property QtObject theme
    color: "theme.surface"
    radius: 14
    border.color: "theme.borderStrong"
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
            Label { text: "SAVED LOCALLY"; color: "theme.success"; font.pixelSize: 10; font.letterSpacing: 1.2 }
            ToolButton { text: "×"; onClicked: root.closeRequested() }
        }

        Label {
            Layout.fillWidth: true
            text: "Your notes stay on this device. Cloud sync is not enabled."
            color: "theme.textSecondary"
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
            color: "theme.textPrimary"
            font.pixelSize: 15
            background: Rectangle {
                color: "theme.canvas"
                radius: 8
                border.color: "theme.borderStrong"
            }
            onTextChanged: noteStorage.content = text
        }

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: editor.text.length + " characters"
                color: "theme.textMuted"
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
