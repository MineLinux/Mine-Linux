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
    property string statusMessage: ""

    MineTheme { id: mineTheme }

    function serviceAvailable(key) {
        const state = shellBridge.serviceStatus[key] || {}
        return !!state.available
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
                { label: "Web Browser", glyph: "◎", action: "web" },
                { label: "Mine Settings", glyph: "⚙", action: "settings" },
                { label: "Mine Update", glyph: "↻", action: "update" },
                { label: "Mine Notes", glyph: "▧", action: "notes" },
                { label: "Mine Monitor", glyph: "▥", action: "monitor" },
                { label: "Workspaces", glyph: "▦", action: "workspace" }
            ]

            delegate: Button {
                id: hotbarButton
                required property var modelData
                width: (hotbarItems.width - hotbarItems.spacing * 8) / 9
                height: hotbarItems.height
                hoverEnabled: true
                text: modelData.glyph
                Accessible.name: modelData.label
                Accessible.description: "Open " + modelData.label
                ToolTip.visible: hovered
                ToolTip.text: modelData.label
                ToolTip.delay: 450

                contentItem: Text {
                    text: hotbarButton.text
                    color: "mineTheme.textPrimary"
                    font.pixelSize: 21
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 4
                    color: parent.down ? "mineTheme.surfaceOverlay" : parent.hovered ? "mineTheme.border" : "transparent"
                    border.width: parent.activeFocus ? 2 : 0
                    border.color: mineTheme.focus
                }

                onClicked: {
                    switch (modelData.action) {
                    case "launcher":
                        if (root.launcherOpen) root.launcherOpen = false
                        else { root.launcherFocusReturnItem = hotbarButton; root.launcherOpen = true }
                        break
                    case "terminal":
                        if (!shellBridge.launchTerminal()) root.statusMessage = "Mine Terminal could not be started."
                        break
                    case "files":
                        if (!shellBridge.launchFileManager()) root.statusMessage = "The default file manager could not open your home folder."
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
                    default:
                        root.statusMessage = modelData.label + " integration is not available in this build."
                        break
                    }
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
                { id: "__settings", name: "Mine Settings", icon: "preferences-system", genericName: "System preferences", categories: ["Settings"] },
                { id: "__monitor", name: "Mine Monitor", icon: "utilities-system-monitor", genericName: "System monitor", categories: ["System", "Utilities"] },
                { id: "__notes", name: "Mine Notes", icon: "accessories-text-editor", genericName: "Text editor", categories: ["Office", "Utilities"] }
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

            GridView {
                id: appGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: 142
                cellHeight: 92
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

                delegate: Button {
                    required property var modelData
                    width: appGrid.cellWidth - 8
                    height: appGrid.cellHeight - 8
                    text: modelData.name
                    icon.name: modelData.icon
                    display: AbstractButton.TextUnderIcon
                    onClicked: {
                        if (modelData.id === "__settings") {
                            root.settingsOpen = true
                        } else if (modelData.id === "__monitor") {
                            root.monitorOpen = true
                        } else if (modelData.id === "__notes") {
                            root.notesOpen = true
                        } else if (!shellBridge.launchDesktopEntry(modelData.id)) {
                            root.statusMessage = "Could not launch " + modelData.name + "."
                        }
                        root.launcherOpen = false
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
