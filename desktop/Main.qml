import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

ApplicationWindow {
    id: root
    visible: true
    visibility: Window.FullScreen
    title: "MineLinux"
    color: "#18202a"

    property bool inventoryOpen: false
    property bool settingsOpen: false
    property bool monitorOpen: false
    property bool notesOpen: false
    property string statusMessage: ""

    function serviceAvailable(key) {
        const state = shellBridge.serviceStatus[key] || {}
        return !!state.available
    }

    Settings {
        id: preferences
        category: "FirstRun"
        property bool welcomeComplete: false
        property string language: "English (United States)"
        property string keyboard: "Default"
        property string timezone: "System default"
    }

    Settings {
        id: desktopPreferences
        category: "DesktopPreferences"
        property string wallpaperMode: "Panorama (when installed)"
        property bool showDate: true
    }

    Timer {
        interval: 3500
        running: root.statusMessage.length > 0
        onTriggered: root.statusMessage = ""
    }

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
        source: "file:///usr/share/backgrounds/minelinux/mine-panorama.svg"
        visible: desktopPreferences.wallpaperMode === "Panorama (when installed)"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.72
    }

    Rectangle { anchors.fill: parent; color: "#101820"; opacity: 0.25 }

    Column {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 36
        anchors.topMargin: 30
        spacing: 7
        Text {
            text: "MineLinux"
            color: "#ffffff"
            font.pixelSize: 30
            font.weight: Font.DemiBold
        }
        Text {
            visible: desktopPreferences.showDate
            text: Qt.formatDate(new Date(), "dddd, d MMMM")
            color: "#d5e0e7"
            font.pixelSize: 14
        }
    }

    MineHotbar {
        id: hotbar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 22
        width: Math.min(parent.width * 0.72, 720)
        height: width * 22.0 / 182.0

        onActionTriggered: (action, label) => {
            switch (action) {
            case "launcher": root.inventoryOpen = !root.inventoryOpen; break
            case "terminal":
                if (!shellBridge.launchTerminal()) root.statusMessage = "Mine Terminal could not be started."
                break
            case "files":
                if (!shellBridge.launchDesktopEntry("org.kde.dolphin")) root.statusMessage = "Mine Explorer is not installed or has no registered launcher."
                break
            case "web":
                if (!shellBridge.launchDesktopEntry("firefox")) root.statusMessage = "No Firefox desktop entry was found."
                break
            case "settings": root.settingsOpen = true; break
            case "update":
                if (!shellBridge.launchUpdater()) root.statusMessage = "Mine Update is not installed yet."
                break
            case "notes": root.notesOpen = true; break
            case "monitor": root.monitorOpen = true; break
            default: root.statusMessage = label + " integration is not available in this build."; break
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
        width: clockLabel.implicitWidth + 28
        height: 42

        Text {
            id: clockLabel
            anchors.centerIn: parent
            color: "#ffffff"
            font.pixelSize: 14
            text: Qt.formatTime(new Date(), "hh:mm")
        }
        Timer {
            interval: 15000
            running: true
            repeat: true
            onTriggered: clockLabel.text = Qt.formatTime(new Date(), "hh:mm")
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 76
        anchors.rightMargin: 24
        width: serviceIndicators.implicitWidth + 24
        height: 34
        radius: 7
        color: "#990c141b"
        border.color: "#446c8294"

        Row {
            id: serviceIndicators
            anchors.centerIn: parent
            spacing: 12
            Repeater {
                model: [
                    { key: "network", label: "NET" },
                    { key: "audio", label: "AUDIO" },
                    { key: "bluetooth", label: "BT" },
                    { key: "display", label: "DISPLAY" }
                ]
                delegate: Label {
                    required property var modelData
                    text: modelData.label + (root.serviceAvailable(modelData.key) ? " ✓" : " —")
                    color: root.serviceAvailable(modelData.key) ? "#a9d7a7" : "#e5c98e"
                    font.pixelSize: 10
                    font.bold: true
                    ToolTip.visible: indicatorMouse.containsMouse
                    ToolTip.text: { const state = shellBridge.serviceStatus[modelData.key] || {}; return state.summary || state.state || "Checking service" }
                    MouseArea { id: indicatorMouse; anchors.fill: parent; hoverEnabled: true }
                }
            }
        }
    }

    Rectangle {
        visible: root.statusMessage.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: hotbar.top
        anchors.bottomMargin: 16
        radius: 8
        color: "#ed512d2d"
        border.color: "#d98b70"
        width: Math.min(parent.width - 40, messageLabel.implicitWidth + 32)
        height: 44
        Label {
            id: messageLabel
            anchors.centerIn: parent
            text: root.statusMessage
            color: "white"
        }
    }

    MineInventory {
        visible: root.inventoryOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 1080)
        height: Math.min(parent.height - 80, 680)
        bridge: shellBridge
        onCloseRequested: root.inventoryOpen = false
    }

    MineSettings {
        visible: root.settingsOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 920)
        height: Math.min(parent.height - 70, 620)
        bridge: shellBridge
        wallpaperMode: desktopPreferences.wallpaperMode
        showDate: desktopPreferences.showDate
        onWallpaperModeSelected: mode => desktopPreferences.wallpaperMode = mode
        onShowDateSelected: enabled => desktopPreferences.showDate = enabled
        onCloseRequested: root.settingsOpen = false
    }

    MineMonitor {
        visible: root.monitorOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 900)
        height: Math.min(parent.height - 70, 590)
        onCloseRequested: root.monitorOpen = false
    }

    MineNotes {
        visible: root.notesOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 860)
        height: Math.min(parent.height - 70, 600)
        onCloseRequested: root.notesOpen = false
    }

    MineWelcome {
        bridge: shellBridge
        visible: !preferences.welcomeComplete
        onFinished: {
            preferences.language = selectedLanguage
            preferences.keyboard = selectedKeyboard
            preferences.timezone = selectedTimezone
            preferences.welcomeComplete = true
        }
    }

    Shortcut {
        sequence: "Meta"
        onActivated: root.inventoryOpen = !root.inventoryOpen
    }
    Shortcut {
        sequence: "Ctrl+Alt+T"
        onActivated: {
            if (!shellBridge.launchTerminal()) root.statusMessage = "Mine Terminal could not be started."
        }
    }
    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (root.notesOpen) root.notesOpen = false
            else if (root.monitorOpen) root.monitorOpen = false
            else if (root.settingsOpen) root.settingsOpen = false
            else root.inventoryOpen = false
        }
    }
}
