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

    // The panorama is an asset slot. A licensed, approved panorama image can
    // be installed at this path without changing the shell implementation.
    Image {
        anchors.fill: parent
        source: "file:///usr/share/backgrounds/minelinux/panorama.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.72
    }

    Rectangle {
        anchors.fill: parent
        color: "#101820"
        opacity: 0.25
    }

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

    // Authentic Java hotbar texture is intentionally not imitated here.
    // Install a properly licensed asset at this path; slots remain transparent
    // so the real texture can show through.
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
                { label: "Launcher", glyph: "◆", id: "" },
                { label: "Terminal", glyph: ">_", id: "foot" },
                { label: "Files", glyph: "▤", id: "org.kde.dolphin" },
                { label: "Web", glyph: "◎", id: "firefox" },
                { label: "Mine Settings", glyph: "⚙", id: "" },
                { label: "Mine Software", glyph: "✚", id: "" },
                { label: "Notes", glyph: "▧", id: "" },
                { label: "Monitor", glyph: "▥", id: "" },
                { label: "Workspace", glyph: "▦", id: "" }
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
                        if (index === 0) {
                            root.launcherOpen = !root.launcherOpen
                        } else if (modelData.id.length > 0) {
                            shellBridge.launchDesktopEntry(modelData.id)
                        } else {
                            root.launcherOpen = true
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
        width: Math.min(parent.width - 40, 520)
        height: 340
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
                placeholderText: "Search applications"
                onAccepted: {
                    const query = text.trim().toLowerCase()
                    if (query.includes("terminal")) shellBridge.launchDesktopEntry("foot")
                    else if (query.includes("file")) shellBridge.launchDesktopEntry("org.kde.dolphin")
                    else if (query.includes("web") || query.includes("browser")) shellBridge.launchDesktopEntry("firefox")
                    root.launcherOpen = false
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: [
                        { name: "Terminal", id: "foot", glyph: ">_" },
                        { name: "Files", id: "org.kde.dolphin", glyph: "▤" },
                        { name: "Web", id: "firefox", glyph: "◎" }
                    ]
                    delegate: Button {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 78
                        text: modelData.glyph + "\n" + modelData.name
                        onClicked: {
                            shellBridge.launchDesktopEntry(modelData.id)
                            root.launcherOpen = false
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
            Label {
                text: "Window management is provided by labwc."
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
        sequence: "Escape"
        onActivated: root.launcherOpen = false
    }
}
