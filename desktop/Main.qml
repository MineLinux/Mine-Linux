import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

ApplicationWindow {
    id: root
    visible: true
    visibility: Window.FullScreen
    title: "MineLinux"
    color: mineTheme.canvas

    property bool launcherOpen: false
    property Item launcherFocusReturnItem: null
    property bool settingsOpen: false
    property bool monitorOpen: false
    property bool notesOpen: false
    property bool quickSettingsOpen: false
    property string statusMessage: ""

    MineTheme { id: mineTheme }

    function serviceAvailable(key) {
        const state = shellBridge.serviceStatus[key] || {}
        return !!state.available
    }

    function appForId(id) {
        const builtins = {
            "__terminal": { id: id, name: "Mine Terminal", icon: "minelinux-terminal", action: "terminal" },
            "__files": { id: id, name: "Mine Explorer", icon: "minelinux-explorer", action: "files" },
            "__settings": { id: id, name: "Mine Settings", icon: "minelinux-settings", action: "settings" },
            "__notes": { id: id, name: "Mine Notes", icon: "minelinux-notes", action: "notes" },
            "__monitor": { id: id, name: "Mine Monitor", icon: "minelinux-monitor", action: "monitor" },
            "__update": { id: id, name: "Mine Update", icon: "minelinux-update", action: "update" },
            "__launcher": { id: id, name: "Applications", icon: "minelinux-launcher", action: "launcher" },
            "__workspace": { id: id, name: "Workspaces", icon: "minelinux-workspaces", action: "workspace" }
        }
        if (builtins[id]) return builtins[id]
        return shellBridge.applications.find(app => app.id === id) || null
    }
    function hotbarModel() {
        const items = [appForId("__launcher")]
        desktopPreferences.pinnedApplicationIds.forEach(id => {
            const app = appForId(id)
            if (app && items.length < 9) items.push(app)
        })
        return items
    }
    function recordRecent(id) {
        const recent = desktopPreferences.recentApplicationIds.filter(value => value !== id)
        recent.unshift(id)
        desktopPreferences.recentApplicationIds = recent.slice(0, 12)
    }
    function launchApplication(app) {
        if (!app) return
        let ok = false
        switch (app.action || app.id) {
        case "terminal": case "__terminal": ok = shellBridge.launchTerminal(); break
        case "files": case "__files": ok = shellBridge.launchFileManager(); break
        case "settings": case "__settings": root.settingsOpen = true; ok = true; break
        case "notes": case "__notes": root.notesOpen = true; ok = true; break
        case "monitor": case "__monitor": root.monitorOpen = true; ok = true; break
        case "update": case "__update": ok = shellBridge.launchUpdater(); break
        case "workspace": case "__workspace": root.statusMessage = "Workspace controls are not available yet."; break
        default: ok = shellBridge.launchDesktopEntry(app.id)
        }
        if (ok) recordRecent(app.id)
        else root.statusMessage = "Could not open " + app.name + "."
        root.launcherOpen = false
    }
    function toggleFavorite(id) {
        let values = desktopPreferences.favoriteApplicationIds.slice()
        values = values.includes(id) ? values.filter(value => value !== id) : [id].concat(values)
        desktopPreferences.favoriteApplicationIds = values.slice(0, 12)
    }
    function togglePinned(id) {
        let values = desktopPreferences.pinnedApplicationIds.slice()
        values = values.includes(id) ? values.filter(value => value !== id) : values.concat([id])
        desktopPreferences.pinnedApplicationIds = values.slice(0, 8)
    }
    function movePinned(id, delta) {
        let values = desktopPreferences.pinnedApplicationIds.slice()
        const index = values.indexOf(id)
        const target = index + delta
        if (index < 0 || target < 0 || target >= values.length) return
        const item = values[index]
        values.splice(index, 1)
        values.splice(target, 0, item)
        desktopPreferences.pinnedApplicationIds = values
    }
    function isAppActive(id) {
        const active = shellBridge.activeWindowAppId.toLowerCase()
        const appId = id.toLowerCase().replace(/\.desktop$/, "")
        return active.length > 0 && (active === appId || active === appId.replace(/^__/, ""))
    }

    onLauncherOpenChanged: {
        if (!launcherOpen && launcherFocusReturnItem) {
            const focusTarget = launcherFocusReturnItem
            Qt.callLater(function() {
                if (focusTarget.visible && focusTarget.enabled)
                    focusTarget.forceActiveFocus()
            })
        }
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
        property var pinnedApplicationIds: ["__terminal", "__files", "__settings", "__notes", "__monitor", "__update"]
        property var favoriteApplicationIds: []
        property var recentApplicationIds: []
    }

    Timer {
        interval: 3500
        running: root.statusMessage.length > 0
        onTriggered: root.statusMessage = ""
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "mineTheme.surfaceRaised" }
            GradientStop { position: 0.55; color: "mineTheme.surface" }
            GradientStop { position: 1.0; color: "mineTheme.canvas" }
        }
    }

    Image {
        anchors.fill: parent
        source: "file:///usr/share/backgrounds/minelinux/panorama.jpg"
        visible: desktopPreferences.wallpaperMode === "Panorama (when installed)"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.72
    }

    Rectangle { anchors.fill: parent; color: "mineTheme.canvas"; opacity: 0.25 }

    Column {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 36
        anchors.topMargin: 30
        spacing: 7
        Text {
            text: "MineLinux"
            color: mineTheme.textPrimary
            font.pixelSize: 30
            font.weight: Font.DemiBold
        }
        Text {
            visible: desktopPreferences.showDate
            text: Qt.formatDate(new Date(), "dddd, d MMMM")
            color: mineTheme.textSecondary
            font.pixelSize: 14
        }
        Text {
            text: shellBridge.windowTrackingAvailable
                ? (shellBridge.activeWindowAppId.length ? "Active: " + shellBridge.activeWindowAppId : "No active window")
                : "Window tracking unavailable"
            color: mineTheme.textMuted
            font.pixelSize: 12
        }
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
            model: root.hotbarModel()

            delegate: Button {
                id: hotbarButton
                required property var modelData
                width: (hotbarItems.width - hotbarItems.spacing * 8) / 9
                height: hotbarItems.height
                hoverEnabled: true
                text: ""
                icon.name: modelData.icon
                icon.width: 22
                icon.height: 22
                display: AbstractButton.IconOnly
                Accessible.name: modelData.name
                Accessible.description: "Open " + modelData.name
                ToolTip.visible: hovered
                ToolTip.text: modelData.name
                ToolTip.delay: 450

                background: Rectangle {
                    radius: 4
                    color: parent.down ? "mineTheme.surfaceOverlay" : parent.hovered ? "mineTheme.border" : "transparent"
                    border.width: root.isAppActive(modelData.id) ? 3 : (parent.activeFocus ? 2 : 0)
                    border.color: root.isAppActive(modelData.id) ? mineTheme.accent : mineTheme.focus
                }

                onClicked: {
                    if (modelData.action === "launcher") {
                        if (root.launcherOpen) root.launcherOpen = false
                        else { root.launcherFocusReturnItem = hotbarButton; root.launcherOpen = true }
                    } else root.launchApplication(modelData)
                }
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 24
        radius: 8
        color: mineTheme.surface
        border.color: mineTheme.border
        width: clockLabel.implicitWidth + 28
        height: 42

        Text {
            id: clockLabel
            anchors.centerIn: parent
            color: "mineTheme.textPrimary"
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
        color: "mineTheme.surface"
        border.color: "mineTheme.border"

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
                    color: root.serviceAvailable(modelData.key) ? "mineTheme.success" : "mineTheme.warning"
                    font.pixelSize: 10
                    font.bold: true
                    ToolTip.visible: indicatorMouse.containsMouse
                    ToolTip.text: { const state = shellBridge.serviceStatus[modelData.key] || {}; return state.summary || state.state || "Checking service" }
                    MouseArea { id: indicatorMouse; anchors.fill: parent; hoverEnabled: true }
                }
            }
            ToolButton { text: "☷"; Accessible.name: "Open quick settings"; onClicked: root.quickSettingsOpen = !root.quickSettingsOpen }
        }
    }

    Rectangle {
        id: quickSettingsPanel
        visible: root.quickSettingsOpen
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 118
        anchors.rightMargin: 24
        width: 310
        height: 270
        radius: 10
        color: mineTheme.surfaceRaised
        border.color: mineTheme.borderStrong
        z: 20
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            Label { text: "Quick Settings"; color: mineTheme.textPrimary; font.pixelSize: 18; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Wi-Fi"; color: mineTheme.textPrimary }
                Item { Layout.fillWidth: true }
                Button {
                    text: (shellBridge.serviceStatus.network || {}).wifiEnabled ? "Turn off" : "Turn on"
                    enabled: root.serviceAvailable("network")
                    onClicked: shellBridge.setWifiEnabled(!(shellBridge.serviceStatus.network || {}).wifiEnabled)
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Bluetooth"; color: mineTheme.textPrimary }
                Item { Layout.fillWidth: true }
                Button {
                    text: (shellBridge.serviceStatus.bluetooth || {}).powered ? "Turn off" : "Turn on"
                    enabled: root.serviceAvailable("bluetooth")
                    onClicked: shellBridge.setBluetoothEnabled(!(shellBridge.serviceStatus.bluetooth || {}).powered)
                }
            }
            Label { text: "Output volume"; color: mineTheme.textPrimary }
            Slider {
                Layout.fillWidth: true
                from: 0; to: 100
                value: shellBridge.audioStatus.volume || 0
                enabled: !!shellBridge.audioStatus.available
                onMoved: shellBridge.setAudioVolume(Math.round(value))
            }
            RowLayout {
                Layout.fillWidth: true
                Button {
                    text: shellBridge.audioStatus.muted ? "Unmute" : "Mute"
                    enabled: !!shellBridge.audioStatus.available
                    onClicked: shellBridge.setAudioMuted(!shellBridge.audioStatus.muted)
                }
                Item { Layout.fillWidth: true }
                ToolButton { text: "Close"; onClicked: root.quickSettingsOpen = false }
            }
        }
    }

    Rectangle {
        visible: root.statusMessage.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: hotbarTexture.top
        anchors.bottomMargin: 16
        radius: 8
        color: "mineTheme.danger"
        border.color: mineTheme.danger
        width: Math.min(parent.width - 40, messageLabel.implicitWidth + 32)
        height: 44
        Label {
            id: messageLabel
            anchors.centerIn: parent
            text: root.statusMessage
            color: "white"
        }
    }

    Rectangle {
        id: launcherPanel
        visible: root.launcherOpen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: hotbarTexture.top
        anchors.bottomMargin: 12
        width: Math.min(parent.width - 40, 650)
        height: Math.min(parent.height - 100, 470)
        radius: 12
        color: mineTheme.surfaceRaised
        border.color: mineTheme.borderStrong

        property var filteredApplications: []

        function updateCategories() {
            const categories = new Set()
            shellBridge.applications.forEach(app => {
                (app.categories || []).forEach(category => categories.add(category))
            })
            categoryFilter.model = ["All applications"].concat(Array.from(categories).sort())
        }

        function updateFilter(query) {
            const term = query.trim().toLowerCase()
            const builtins = [
                { id: "__settings", name: "Mine Settings", icon: "minelinux-settings", genericName: "System preferences", categories: ["Settings"] },
                { id: "__monitor", name: "Mine Monitor", icon: "minelinux-monitor", genericName: "System monitor", categories: ["System", "Utilities"] },
                { id: "__notes", name: "Mine Notes", icon: "minelinux-notes", genericName: "Text editor", categories: ["Office", "Utilities"] }
            ]
            const allApplications = builtins.concat(shellBridge.applications)
            const selectedCategory = categoryFilter.currentText
            filteredApplications = allApplications.filter(app => {
                const searchable = [
                    app.name, app.genericName, app.comment, app.id,
                    (app.keywords || []).join(" "),
                    (app.categories || []).join(" ")
                ].join(" ").toLowerCase()
                const matchesText = term.length === 0 || searchable.includes(term)
                const matchesCategory = selectedCategory === "All applications" ||
                    (app.categories || []).includes(selectedCategory)
                return matchesText && matchesCategory
            })
            appGrid.currentIndex = filteredApplications.length > 0 ? 0 : -1
        }

        onVisibleChanged: {
            if (visible) {
                shellBridge.refreshApplications()
                updateCategories()
                updateFilter(search.text)
                Qt.callLater(function() { search.forceActiveFocus() })
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: "Mine Applications"
                    color: "mineTheme.textPrimary"
                    font.pixelSize: 21
                    font.weight: Font.DemiBold
                }
                Item { Layout.fillWidth: true }
                ToolButton { text: "×"; onClicked: root.launcherOpen = false }
            }

            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search installed applications"
                onTextChanged: launcherPanel.updateFilter(text)
                Keys.onDownPressed: function(event) {
                    if (appGrid.count > 0) {
                        appGrid.currentIndex = 0
                        appGrid.forceActiveFocus()
                    }
                    event.accepted = true
                }
                Keys.onEscapePressed: function(event) {
                    root.launcherOpen = false
                    event.accepted = true
                }
            }

            ComboBox {
                id: categoryFilter
                Layout.fillWidth: true
                model: ["All applications"]
                Accessible.name: "Filter applications by category"
                onCurrentTextChanged: launcherPanel.updateFilter(search.text)
            }

            Label { text: "Favorites"; color: mineTheme.textSecondary; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                Repeater {
                    model: desktopPreferences.favoriteApplicationIds.slice(0, 5)
                    delegate: ToolButton {
                        required property string modelData
                        text: root.appForId(modelData) ? root.appForId(modelData).name : modelData
                        onClicked: root.launchApplication(root.appForId(modelData))
                    }
                }
            }
            Label { text: "Recent"; color: mineTheme.textSecondary; font.bold: true }
            RowLayout {
                Layout.fillWidth: true
                Repeater {
                    model: desktopPreferences.recentApplicationIds.slice(0, 5)
                    delegate: ToolButton {
                        required property string modelData
                        text: root.appForId(modelData) ? root.appForId(modelData).name : modelData
                        onClicked: root.launchApplication(root.appForId(modelData))
                    }
                }
            }
            GridView {
                id: appGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: 142
                cellHeight: 122
                keyNavigationEnabled: true
                keyNavigationWraps: true
                model: launcherPanel.filteredApplications
                Keys.onReturnPressed: function(event) {
                    if (currentItem) currentItem.click()
                    event.accepted = true
                }
                Keys.onEscapePressed: function(event) {
                    root.launcherOpen = false
                    event.accepted = true
                }

                delegate: Item {
                    required property var modelData
                    function click() { launchButton.click() }
                    width: appGrid.cellWidth - 8
                    height: appGrid.cellHeight - 8
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 1
                        Button { id: launchButton; Layout.fillWidth: true; Layout.fillHeight: true; text: modelData.name; icon.name: modelData.icon; display: AbstractButton.TextUnderIcon; onClicked: root.launchApplication(modelData) }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            ToolButton { text: desktopPreferences.favoriteApplicationIds.includes(modelData.id) ? "★" : "☆"; Accessible.name: "Toggle favorite for " + modelData.name; onClicked: root.toggleFavorite(modelData.id) }
                            ToolButton { text: desktopPreferences.pinnedApplicationIds.includes(modelData.id) ? "Unpin" : "Pin"; Accessible.name: "Toggle hotbar pin for " + modelData.name; onClicked: root.togglePinned(modelData.id) }
                            ToolButton { text: "↑"; enabled: desktopPreferences.pinnedApplicationIds.indexOf(modelData.id) > 0; onClicked: root.movePinned(modelData.id, -1) }
                            ToolButton { text: "↓"; enabled: desktopPreferences.pinnedApplicationIds.indexOf(modelData.id) >= 0 && desktopPreferences.pinnedApplicationIds.indexOf(modelData.id) < desktopPreferences.pinnedApplicationIds.length - 1; onClicked: root.movePinned(modelData.id, 1) }
                        }
                    }
                }
            }

            Label {
                visible: appGrid.count === 0
                Layout.fillWidth: true
                text: search.text.trim().length > 0 ? "No applications match your search." : "No applications are available in this category."
                color: mineTheme.textSecondary
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: mineTheme.textBody
            }

            Label {
                text: appGrid.count + " applications · discovered from installed desktop entries"
                color: mineTheme.textSecondary
                font.pixelSize: mineTheme.textCaption
            }
        }
    }

    MineSettings {
        theme: mineTheme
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
        theme: mineTheme
        visible: root.monitorOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 900)
        height: Math.min(parent.height - 70, 590)
        onCloseRequested: root.monitorOpen = false
    }

    MineNotes {
        theme: mineTheme
        visible: root.notesOpen
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 860)
        height: Math.min(parent.height - 70, 600)
        onCloseRequested: root.notesOpen = false
    }

    MineWelcome {
        theme: mineTheme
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
        onActivated: {
            if (root.launcherOpen) root.launcherOpen = false
            else {
                root.launcherFocusReturnItem = root.activeFocusItem
                root.launcherOpen = true
            }
        }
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
            else root.launcherOpen = false
        }
    }
}
