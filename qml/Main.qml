import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

ApplicationWindow {
    id: root
    visible: true
    visibility: Window.Maximized
    width: 1366; height: 768
    minimumWidth: 980; minimumHeight: 640
    title: "MineLinux Desktop Environment"
    flags: Qt.FramelessWindowHint
    color: "#111a19"

    Settings {
        id: preferences
        category: "desktop"
        property bool firstRunComplete: false
        property bool showWidgets: true
        property bool achievementNotices: true
        property string accent: "#91c83e"
    }

    property int topZ: 20
    property var renderedHotbarSlots: {
        var result = root.hotbarSlots.slice(0, 4)
        var seen = {}
        for (var i = 0; i < result.length; ++i) seen[result[i].appId] = true
        var running = windowTracker.windows
        for (var j = 0; j < running.length && result.length < 9; ++j) {
            var item = running[j]
            if (!item.appId || seen[item.appId]) continue
            seen[item.appId] = true
            result.push({appId: item.appId, glyph: (item.title || item.appId).charAt(0).toUpperCase(),
                         label: item.title || item.appId, window: true})
        }
        while (result.length < 9)
            result.push({appId: "", glyph: "·", label: "Empty slot", window: false})
        return result.slice(0, 9)
    }
    function internalAppRunning(appId) {
        if (appId === "settings") return settingsWindow.visible
        if (appId === "monitor") return monitorWindow.visible
        if (appId === "files") return filesWindow.visible
        if (appId === "terminal") return terminalWindow.visible
        return false
    }
    property bool launcherOpen: false
    property bool quickSettingsOpen: false
    property bool welcomeOpen: !preferences.firstRunComplete
    property string noticeText: ""
    property var hotbarSlots: [
        {appId: "settings", glyph: "⚙", label: "Mine Settings"},
        {appId: "monitor", glyph: "▥", label: "Mine Monitor"},
        {appId: "files", glyph: "▤", label: "Mine Explorer"},
        {appId: "terminal", glyph: "⌘", label: "Mine Terminal"},
        {appId: "", glyph: "·", label: "Empty slot"},
        {appId: "", glyph: "·", label: "Empty slot"},
        {appId: "", glyph: "·", label: "Empty slot"},
        {appId: "", glyph: "·", label: "Empty slot"},
        {appId: "", glyph: "·", label: "Empty slot"}
    ]
    function raiseWindow() { topZ += 1; return topZ }
    function notify(message) { noticeText = message; noticeTimer.restart() }
    function openApp(appId) {
        applicationCatalog.recordRecent(appId)
        launcherOpen = false
        quickSettingsOpen = false
        if (appId === "settings") { settingsWindow.visible = true; settingsWindow.z = raiseWindow() }
        else if (appId === "monitor") { monitorWindow.visible = true; monitorWindow.z = raiseWindow() }
        else if (appId === "files") { filesWindow.visible = true; filesWindow.z = raiseWindow() }
        else if (appId === "terminal") { terminalWindow.visible = true; terminalWindow.z = raiseWindow() }
    }

    Shortcut {
        sequence: "/"; context: Qt.WindowShortcut
        enabled: !appSearch.activeFocus
        onActivated: root.openApp("terminal")
    }
    Shortcut { sequence: "Ctrl+Alt+T"; context: Qt.WindowShortcut; onActivated: root.openApp("terminal") }
    Shortcut { sequence: "Super+Space"; context: Qt.WindowShortcut; onActivated: root.launcherOpen = !root.launcherOpen }
    Shortcut {
        sequence: "Escape"; context: Qt.WindowShortcut
        onActivated: { root.launcherOpen = false; root.quickSettingsOpen = false }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#172421" }
            GradientStop { position: 0.56; color: "#24332c" }
            GradientStop { position: 1.0; color: "#101817" }
        }
    }
    Canvas {
        anchors.fill: parent
        opacity: 0.11
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = "#91a58d"; ctx.lineWidth = 1
            const step = 48
            for (let x = 0; x < width; x += step) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke() }
            for (let y = 0; y < height; y += step) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke() }
        }
    }

    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: 48; color: "#111a19"; opacity: 0.94; border.color: "#34443b"; border.width: 1
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 18; anchors.rightMargin: 18; spacing: 12
            Text { text: "M"; color: preferences.accent; font.pixelSize: 19; font.bold: true }
            Text { text: "MINE LINUX"; color: "#edf3e8"; font.pixelSize: 11; font.bold: true; font.letterSpacing: 2 }
            Rectangle { width: 1; height: 18; color: "#405047" }
            Text { text: "DESKTOP"; color: "#90a195"; font.pixelSize: 10; font.letterSpacing: 1 }
            Item { Layout.fillWidth: true }
            Text { text: systemBridge.wifiAvailable ? (systemBridge.wifiEnabled ? "◉  NETWORK" : "○  NETWORK") : "—  NETWORK"; color: "#c3d0c5"; font.pixelSize: 10 }
            Text { text: systemBridge.audioAvailable ? (systemBridge.audioMuted ? "◌  MUTED" : "◖  AUDIO") : "—  AUDIO"; color: "#c3d0c5"; font.pixelSize: 10 }
            Text { text: systemBridge.bluetoothAvailable ? "ᛒ  BT" : "—  BT"; color: "#c3d0c5"; font.pixelSize: 10 }
            Text {
                text: windowTracker.available ? ("▣  " + windowTracker.windows.length + " WINDOWS") : "▣  WINDOW TRACKING OFF"
                color: windowTracker.available ? preferences.accent : "#84958a"
                font.pixelSize: 10
            }
            Button { text: "QUICK SETTINGS"; onClicked: root.quickSettingsOpen = !root.quickSettingsOpen }
            Text {
                id: clockText
                color: "#edf3e8"; font.pixelSize: 11
                text: Qt.formatDateTime(new Date(), "ddd d MMM  hh:mm")
                Timer {
                    interval: 30000; running: true; repeat: true
                    onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd d MMM  hh:mm")
                }
            }
        }
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 28; anchors.top: parent.top; anchors.topMargin: 82
        text: "WELCOME TO YOUR WORLD"; color: "#91a58d"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 2
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 28; anchors.top: parent.top; anchors.topMargin: 105
        text: "Build. Explore. Play."; color: "#e8f0df"; font.pixelSize: 29; font.bold: true
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 30; anchors.top: parent.top; anchors.topMargin: 150
        width: 330; text: "A Linux desktop with an original inventory-inspired interface."
        color: "#9aaa9e"; font.pixelSize: 12; wrapMode: Text.WordWrap
    }

    Rectangle {
        id: launcher
        visible: root.launcherOpen; z: 200
        x: 24; y: parent.height - height - 94; width: 310; height: 330
        color: "#202c29"; radius: 7; border.color: "#5b6c5c"; border.width: 1
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 9
            Text { text: "INVENTORY"; color: preferences.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 2 }
            Text { text: "What are we opening?"; color: "#edf3e8"; font.pixelSize: 18; font.bold: true }
            Rectangle {
                Layout.fillWidth: true; height: 34; color: "#14201d"; radius: 4; border.color: "#46574c"
                TextInput {
                    id: appSearch
                    Accessible.name: "Search applications"
                    anchors.fill: parent; anchors.leftMargin: 9; anchors.rightMargin: 9
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#edf3e8"; font.pixelSize: 12; clip: true; selectByMouse: true
                    onTextChanged: appList.model = applicationCatalog.search(text)
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 9; anchors.verticalCenter: parent.verticalCenter
                    text: "Search applications"; color: "#75877b"; visible: appSearch.text.length === 0; font.pixelSize: 11
                }
            }
            ListView {
                id: appList
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                model: applicationCatalog.applications
                delegate: RowLayout {
                    width: appList.width; height: 42; spacing: 4
                    Button {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        text: modelData.name
                        icon.name: modelData.icon
                        display: AbstractButton.TextBesideIcon
                        onClicked: {
                            if (modelData.builtin) root.openApp(modelData.appId)
                            else {
                                applicationCatalog.launch(modelData.appId)
                                root.launcherOpen = false
                            }
                        }
                    }
                    ToolButton {
                        Layout.preferredWidth: 38; Layout.fillHeight: true
                        text: modelData.favorite ? "★" : "☆"
                        Accessible.name: modelData.favorite ? "Remove from favorites" : "Add to favorites"
                        onClicked: applicationCatalog.toggleFavorite(modelData.appId)
                    }
                }
                Connections {
                    target: applicationCatalog
                    function onCatalogChanged() { appList.model = applicationCatalog.search(appSearch.text) }
                    function onLaunchFailed(appId, reason) { root.notify(reason) }
                }
                Component.onCompleted: appList.model = applicationCatalog.search("")
            }
            Text { text: "Favorites appear first · recent apps follow · installed apps are discovered automatically."; color: "#84958a"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        }
    }

    Rectangle {
        id: quickPanel
        visible: root.quickSettingsOpen; z: 210
        width: 310; height: 330; x: parent.width - width - 20; y: 58
        color: "#202c29"; radius: 7; border.color: "#5b6c5c"; border.width: 1
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 12
            Text { text: "QUICK SETTINGS"; color: preferences.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 2 }
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Wi-Fi"; color: "#edf3e8"; Layout.fillWidth: true }
                Switch {
                    checked: systemBridge.wifiEnabled; enabled: systemBridge.wifiAvailable
                    Accessible.name: "Toggle Wi-Fi radio"
                    onToggled: if (!systemBridge.setWifiEnabled(checked)) root.notify("Wi-Fi change failed or NetworkManager is unavailable.")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Bluetooth"; color: "#edf3e8"; Layout.fillWidth: true }
                Switch {
                    checked: systemBridge.bluetoothPowered; enabled: systemBridge.bluetoothAvailable
                    Accessible.name: "Toggle Bluetooth power"
                    onToggled: if (!systemBridge.setBluetoothPowered(checked)) root.notify("Bluetooth change failed or the adapter is unavailable.")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Mute audio"; color: "#edf3e8"; Layout.fillWidth: true }
                Switch {
                    checked: systemBridge.audioMuted; enabled: systemBridge.audioAvailable
                    Accessible.name: "Mute default audio output"
                    onToggled: if (!systemBridge.setAudioMuted(checked)) root.notify("Audio change failed or PipeWire is unavailable.")
                }
            }
            Text { text: "Output volume"; color: "#aab9ad"; font.pixelSize: 11 }
            Slider {
                Layout.fillWidth: true; from: 0; to: 100; value: systemBridge.audioVolume
                enabled: systemBridge.audioAvailable
                Accessible.name: "Default audio output volume"
                onPressedChanged: if (!pressed) systemBridge.setAudioVolume(value)
            }
            Text {
                text: "Unavailable controls are disabled. Changes use NetworkManager, PipeWire and BlueZ command interfaces."
                color: "#84958a"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true
            }
        }
    }

    WindowFrame {
        id: settingsWindow; visible: false; z: 10
        x: 360; y: 92; width: 720; height: 510
        title: "Mine Settings"; glyph: "⚙"; page: settingsPage
        raiseWindow: function() { settingsWindow.z = root.raiseWindow() }
        onRequestClose: visible = false
    }
    WindowFrame {
        id: monitorWindow; visible: false; z: 10
        x: 410; y: 110; width: 620; height: 450
        title: "Mine Monitor"; glyph: "▥"; page: monitorPage
        raiseWindow: function() { monitorWindow.z = root.raiseWindow() }
        onRequestClose: visible = false
    }
    WindowFrame {
        id: filesWindow; visible: false; z: 10
        x: 450; y: 130; width: 560; height: 350
        title: "Mine Explorer"; glyph: "▤"; page: filesPage
        raiseWindow: function() { filesWindow.z = root.raiseWindow() }
        onRequestClose: visible = false
    }
    WindowFrame {
        id: terminalWindow; visible: false; z: 10
        x: 470; y: 150; width: 520; height: 320
        title: "Mine Terminal"; glyph: "⌘"; page: terminalPage
        raiseWindow: function() { terminalWindow.z = root.raiseWindow() }
        onRequestClose: visible = false
    }
    WindowFrame {
        id: welcomeWindow; visible: root.welcomeOpen; z: 300
        x: Math.max(40, (root.width - 620) / 2)
        y: Math.max(56, (root.height - 560) / 2)
        width: 620; height: 560
        title: "Mine Welcome"; glyph: "✦"; page: welcomePage
        raiseWindow: function() { welcomeWindow.z = root.raiseWindow() }
        onRequestClose: { preferences.firstRunComplete = true; root.welcomeOpen = false }
    }

    Component { id: settingsPage; SettingsPanel { preferences: preferences } }
    Component { id: monitorPage; MonitorPanel {} }
    Component {
        id: filesPage
        ExternalAppPanel {
            appName: "Mine Explorer"
            description: "Open your installed Linux file manager. This hand-off preserves native file permissions, mounts and desktop integration."
            actionLabel: "Open file manager"
            launchAction: function() { return systemBridge.launchFileManager() }
        }
    }
    Component {
        id: terminalPage
        ExternalAppPanel {
            appName: "Mine Terminal"
            description: "Launch an installed terminal emulator. MineLinux does not execute typed shell text inside the desktop process."
            actionLabel: "Open terminal emulator"
            launchAction: function() { return systemBridge.launchTerminal() }
        }
    }
    Component {
        id: welcomePage
        WelcomePanel {
            preferences: preferences
            onFinished: root.welcomeOpen = false
        }
    }

    Rectangle {
        id: hotbar
        z: 250
        width: 9 * 48 + 18; height: 58
        radius: 5
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 22
        color: "#171f1d"; border.color: "#68766b"; border.width: 2
        Row {
            anchors.centerIn: parent; spacing: 2
            Repeater {
                model: root.renderedHotbarSlots
                delegate: Button {
                    id: slotButton
                    width: 44; height: 44
                    text: modelData.glyph
                    font.pixelSize: modelData.appId === "" ? 20 : 18
                    Accessible.name: modelData.label
                    Accessible.role: Accessible.Button
                    property bool isRunning: modelData.window || root.internalAppRunning(modelData.appId)
                    property bool isActiveWindow: modelData.window && windowTracker.windows.some(
                        function(window) { return window.appId === modelData.appId && window.activated })
                    ToolTip.visible: hovered
                    ToolTip.text: modelData.label
                    onClicked: {
                        if (modelData.appId === "") root.launcherOpen = true
                        else if (modelData.window) windowTracker.activateWindow(modelData.appId)
                        else root.openApp(modelData.appId)
                    }
                    background: Rectangle {
                        radius: 2
                        color: slotButton.isActiveWindow ? "#405a38"
                            : slotButton.hovered || slotButton.activeFocus ? "#43523f" : "#29352f"
                        border.width: slotButton.isActiveWindow || slotButton.activeFocus ? 3 : 1
                        border.color: slotButton.isActiveWindow || slotButton.activeFocus ? preferences.accent : "#566358"
                        Rectangle {
                            anchors.right: parent.right; anchors.bottom: parent.bottom
                            anchors.rightMargin: 3; anchors.bottomMargin: 3
                            width: 6; height: 6; radius: 3
                            color: slotButton.isActiveWindow ? "#f2d36b" : preferences.accent
                            visible: slotButton.isRunning
                        }
                    }
                }
            }
        }
    }
    Button {
        z: 251
        anchors.right: hotbar.left; anchors.rightMargin: 8
        anchors.verticalCenter: hotbar.verticalCenter
        width: 42; height: 44
        text: "M"; font.bold: true
        onClicked: root.launcherOpen = !root.launcherOpen
        Accessible.name: "Open MineLinux application launcher"
    }
    Rectangle {
        visible: preferences.showWidgets
        z: 5
        anchors.left: parent.left; anchors.bottom: parent.bottom
        anchors.leftMargin: 24; anchors.bottomMargin: 26
        width: 180; height: 46; radius: 4
        color: "#1a2622"; border.color: "#435348"
        Row {
            anchors.centerIn: parent; spacing: 10
            Text { text: "CPU " + Math.round(systemBridge.cpuUsage) + "%"; color: "#cbd8c9"; font.pixelSize: 10 }
            Text {
                text: "RAM " + (systemBridge.memoryTotalBytes > 0
                    ? Math.round(systemBridge.memoryUsedBytes * 100 / systemBridge.memoryTotalBytes) + "%" : "—")
                color: "#cbd8c9"; font.pixelSize: 10
            }
        }
    }
    Rectangle {
        visible: root.noticeText.length > 0 && preferences.achievementNotices
        z: 500
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top; anchors.topMargin: 62
        width: Math.min(420, parent.width - 40); height: 48
        radius: 5; color: "#27372b"; border.color: preferences.accent
        Text {
            anchors.centerIn: parent; width: parent.width - 20
            text: "✦  " + root.noticeText; color: "#edf3e8"; font.pixelSize: 11
            wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
        }
    }
    Timer { id: noticeTimer; interval: 3200; onTriggered: root.noticeText = "" }
    Component.onCompleted: {
        systemBridge.refresh()
        if (!preferences.firstRunComplete) root.welcomeOpen = true
    }
}
