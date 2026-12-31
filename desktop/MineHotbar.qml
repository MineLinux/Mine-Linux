import QtQuick
import QtQuick.Controls

Item {
    id: root
    signal actionTriggered(string action, string label)

    readonly property var slots: [
        { label: "Launcher", glyph: "◆", action: "launcher" },
        { label: "Mine Terminal", glyph: ">_", action: "terminal" },
        { label: "Mine Explorer", glyph: "▤", action: "files" },
        { label: "Web Browser", glyph: "◎", action: "web" },
        { label: "Mine Settings", glyph: "⚙", action: "settings" },
        { label: "Mine Update", glyph: "↻", action: "update" },
        { label: "Mine Notes", glyph: "▧", action: "notes" },
        { label: "Mine Monitor", glyph: "▥", action: "monitor" },
        { label: "Workspaces", glyph: "▦", action: "workspace" }
    ]

    Image {
        id: texture
        anchors.fill: parent
        source: "file:///usr/share/minelinux/assets/mine-hotbar.svg"
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        cache: true
    }

    Row {
        anchors.centerIn: parent
        width: parent.width * 180.0 / 182.0
        height: parent.height * 20.0 / 22.0
        spacing: 0

        Repeater {
            model: root.slots
            delegate: ToolButton {
                required property var modelData
                width: parent.width / 9
                height: parent.height
                padding: 0
                text: modelData.glyph
                display: AbstractButton.TextOnly
                font.pixelSize: 21
                font.bold: true
                hoverEnabled: true
                Accessible.name: modelData.label
                Accessible.description: "Open " + modelData.label
                ToolTip.visible: hovered
                ToolTip.text: modelData.label
                ToolTip.delay: 350
                background: Rectangle {
                    color: parent.down ? "#557f9bb0"
                         : parent.hovered ? "#337f9bb0" : "transparent"
                    radius: 3
                    border.width: parent.activeFocus ? 2 : 0
                    border.color: MineTheme.textPrimary
                }
                onClicked: root.actionTriggered(modelData.action, modelData.label)
            }
        }
    }
}
