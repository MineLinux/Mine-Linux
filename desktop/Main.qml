import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    visibility: Window.FullScreen
    title: "MineLinux"
    color: "#18202a"

    property bool launcherOpen: false

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#243747" }
            GradientStop { position: 0.55; color: "#17242d" }
            GradientStop { position: 1.0; color: "#101820" }
        }
    }

    Image {
        anchors.fill: parent
        source: "file:///usr/share/backgrounds/minelinux/panorama.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.72
    }

    Rectangle { anchors.fill: parent; color: "#101820"; opacity: 0.25 }

    Text {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 36
        text: "MineLinux"
        color: "#ffffff"
        font.pixelSize: 30
        font.weight: Font.DemiBold
    }

    Text {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 38
        anchors.topMargin: 78
        text: Qt.formatDate(new Date(), "dddd, d MMMM")
        color: "#d5e0e7"
        font.pixelSize: 14
    }

    Image {
        id: hotbarTexture
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        source: "file:///usr/share/minelinux/assets/java-hotbar.png"
        fillMode: Image.PreserveAspectFit
        width: Math.min(parent.width * 0.72, 720)
        height: width / 9.0
        asynchronous: true
    }

    Row {
        id: hotbarItems
        anchors.centerIn: hotbarTexture
        width: hotbarTexture.width * 0.91
        height: hotbarTexture.height * 0.78
        spacing: 2

        Repeater {
            model: [
                { label: "Launcher", glyph: "◆", action: "launcher" },
                { label: "Mine Terminal", glyph: ">_", action: "terminal" },
                { label: "Files", glyph: "▤", action: "files" },
                { label: "Web", glyph: "◎", action: "web" },
                { label: "Mine Settings", glyph: "⚙", action: "settings" },
                { label: "Mine Update", glyph: "↻", action: "update" },
                { label: "Notes", glyph: "▧", action: "notes" },
                { label: "Monitor", glyph: "▥", action: "monitor" },
                { label: "Workspace", glyph: "▦", action: "workspace" }
            ]

            delegate: Item {
                required property var modelData
                width: (hotbarItems.width - hotbarItems.spacing * 8) / 9
                height: hotbarItems.height

                Rectangle {
                    anchors.fill: parent
                    color: mouse.containsMouse ? "#55ffffff" : "transparent"
                    border.width: mouse.containsMouse ? 1 : 0
                    border.color: "#d9e6ef"
                    radius: 2
                }

                Text {
                    anchors.centerIn: parent
                    text: modelData.glyph
                    color: "#ffffff"
                    font.pixelSize: 21
                    font.bold: true
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        switch (modelData.action) {
                        case "launcher": root.launcherOpen = !root.launcherOpen; break
                        case "terminal": shellBridge.launchTerminal(); break
                        case "files": shellBridge.launchDesktopEntry("org.kde.dolphin"); break
                        case "web": shellBridge.launchDesktopEntry("firefox"); break
                        case "update": shellBridge.launchUpdater(); break
                        default: root.launcherOpen = true; break
                        }
                    }
                }

                ToolTip.visible: mouse.containsMouse
                ToolTip.text: modelData.label
                ToolTip.delay: 450
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 24
        radius: 8
        color: "#990c141b"
        border.color: "#446c8294"
        width: statusRow.implicitWidth + 24
        height: 42

        Row {
            id: statusRow
            anchors.centerIn: parent
            spacing: 14
            Text { text: "◉"; color: "#e7f0f5"; font.pixelSize: 15 }
            Text { text: "♫"; color: "#e7f0f5"; font.pixelSize: 15 }
            Text {
                color: "#ffffff"
                font.pixelSize: 14
                text: Qt.formatTime(new Date(), "hh:mm")
            }
        }
    }

    Rectangle {
        visible: root.launcherOpen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: hotbarTexture.top
        anchors.bottomMargin: 12
        width: Math.min(parent.width - 40, 560)
        height: 370
        radius: 12
        color: "#ee17232d"
        border.color: "#668ba2b4"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Text {
                text: "Mine Software & Applications"
                color: "#ffffff"
                font.pixelSize: 21
                font.weight: Font.DemiBold
            }

            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search applications or commands"
                onAccepted: {
                    const query = text.trim().toLowerCase()
                    if (query.includes("terminal")) shellBridge.launchTerminal()
                    else if (query.includes("update")) shellBridge.launchUpdater()
                    else if (query.includes("file")) shellBridge.launchDesktopEntry("org.kde.dolphin")
                    else if (query.includes("web") || query.includes("browser")) shellBridge.launchDesktopEntry("firefox")
                    root.launcherOpen = false
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 10
                columnSpacing: 10

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 78
                    text: ">_\nMine Terminal"
                    onClicked: { shellBridge.launchTerminal(); root.launcherOpen = false }
                }
                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 78
                    text: "↻\nMine Update"
                    onClicked: { shellBridge.launchUpdater(); root.launcherOpen = false }
                }
                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 78
                    text: "▤\nFiles"
                    onClicked: { shellBridge.launchDesktopEntry("org.kde.dolphin"); root.launcherOpen = false }
                }
                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 78
                    text: "◎\nWeb"
                    onClicked: { shellBridge.launchDesktopEntry("firefox"); root.launcherOpen = false }
                }
            }

            Item { Layout.fillHeight: true }
            Label {
                text: "Meta opens this launcher · Ctrl+Alt+T opens Mine Terminal"
                color: "#b9c8d2"
                font.pixelSize: 12
            }
        }
    }

    Shortcut {
        sequence: "Meta"
        onActivated: root.launcherOpen = !root.launcherOpen
    }

    Shortcut {
        sequence: "Ctrl+Alt+T"
        onActivated: shellBridge.launchTerminal()
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.launcherOpen = false
    }
}
