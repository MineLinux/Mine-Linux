import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#e914202b"
    radius: 12
    border.color: "#7893a7"
    border.width: 1

    property string activeCategory: "Appearance"
    property string wallpaperMode: "Panorama (when installed)"
    property bool showDate: true
    property var bridge
    signal closeRequested()
    signal wallpaperModeSelected(string mode)
    signal showDateSelected(bool enabled)

    readonly property var categories: [
        { name: "Appearance", glyph: "▧" },
        { name: "Desktop", glyph: "▦" },
        { name: "Display", glyph: "▣" },
        { name: "Audio", glyph: "♫" },
        { name: "Network", glyph: "◉" },
        { name: "Bluetooth", glyph: "ᛒ" },
        { name: "Power", glyph: "ϟ" },
        { name: "Users", glyph: "♙" },
        { name: "Language", glyph: "文" },
        { name: "Accessibility", glyph: "◐" },
        { name: "Security", glyph: "⬡" },
        { name: "Maintenance", glyph: "↻" },
        { name: "Account & Cloud", glyph: "◇" }
    ]

    function serviceText(key) {
        if (!bridge) return "System integration is unavailable."
        const state = bridge.serviceStatus[key] || {}
        return state.summary || state.state || "Waiting for service status…"
    }
    property string selectedNetworkUuid: ""
    property string selectedBluetoothAddress: ""
    property string selectedOutputName: ""
    property string selectedDisplayMode: ""
    property real selectedDisplayScale: 1.0
    property int pendingAudioVolume: 0
    property bool audioVolumePending: false
    function selectedOutput() {
        if (!bridge) return null
        for (let i = 0; i < bridge.displayOutputs.length; ++i)
            if (bridge.displayOutputs[i].name === selectedOutputName) return bridge.displayOutputs[i]
        return null
    }

    function modelIndex(model, field, value) {
        if (!model) return -1
        for (let i = 0; i < model.length; ++i)
            if (model[i][field] === value) return i
        return -1
    }

    function syncSelections() {
        if (!bridge) return
        const networks = bridge.networkConnections || []
        if (modelIndex(networks, "uuid", selectedNetworkUuid) < 0)
            selectedNetworkUuid = networks.length ? networks[0].uuid : ""
        const devices = bridge.bluetoothDevices || []
        if (modelIndex(devices, "address", selectedBluetoothAddress) < 0)
            selectedBluetoothAddress = devices.length ? devices[0].address : ""
        const outputs = bridge.displayOutputs || []
        if (modelIndex(outputs, "name", selectedOutputName) < 0) {
            const output = outputs.length ? outputs[0] : null
            selectedOutputName = output ? output.name : ""
            selectedDisplayMode = output ? output.currentMode : ""
            selectedDisplayScale = output ? output.scale : 1.0
        }
        const output = selectedOutput()
        if (output && output.modes.indexOf(selectedDisplayMode) < 0)
            selectedDisplayMode = output.currentMode || (output.modes.length ? output.modes[0] : "")

        // Read the latest bridge models when the deferred UI update executes.
        // A captured QVariantList can already be stale after another async reply.
        Qt.callLater(function() {
            if (!root.bridge) return
            const latestNetworks = root.bridge.networkConnections || []
            const latestDevices = root.bridge.bluetoothDevices || []
            const latestOutputs = root.bridge.displayOutputs || []
            networkPicker.currentIndex = root.modelIndex(latestNetworks, "uuid", root.selectedNetworkUuid)
            bluetoothPicker.currentIndex = root.modelIndex(latestDevices, "address", root.selectedBluetoothAddress)
            outputPicker.currentIndex = root.modelIndex(latestOutputs, "name", root.selectedOutputName)
            const latestOutput = root.selectedOutput()
            modePicker.currentIndex = latestOutput ? latestOutput.modes.indexOf(root.selectedDisplayMode) : -1
            scalePicker.value = root.selectedDisplayScale
        })
    }

    onBridgeChanged: Qt.callLater(function() { root.syncSelections() })
    Component.onCompleted: Qt.callLater(function() { root.syncSelections() })

    Connections {
        target: root.bridge
        function onNetworkConnectionsChanged() { Qt.callLater(function() { root.syncSelections() }) }
        function onBluetoothDevicesChanged() { Qt.callLater(function() { root.syncSelections() }) }
        function onDisplayOutputsChanged() { Qt.callLater(function() { root.syncSelections() }) }
        function onAudioStatusChanged() {
            if (!root.audioVolumePending || audioVolumeSlider.pressed || !root.bridge) return
            const status = root.bridge.audioStatus || {}
            if (!status.available || Math.abs(status.volume - root.pendingAudioVolume) <= 1)
                root.audioVolumePending = false
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        ColumnLayout {
            Layout.preferredWidth: 205
            Layout.fillHeight: true
            spacing: 8
            RowLayout {
                Layout.fillWidth: true
                Label { text: "MINE SETTINGS"; color: "#dce8ef"; font.bold: true; font.pixelSize: 14 }
                Item { Layout.fillWidth: true }
                ToolButton { text: "×"; onClicked: root.closeRequested() }
            }
            TextField { id: categorySearch; Layout.fillWidth: true; placeholderText: "Find a setting" }
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: root.categories.filter(category => category.name.toLowerCase().includes(categorySearch.text.toLowerCase()))
                delegate: ItemDelegate {
                    width: ListView.view.width
                    highlighted: root.activeCategory === modelData.name
                    text: modelData.glyph + "   " + modelData.name
                    onClicked: root.activeCategory = modelData.name
                }
            }
        }

        Rectangle { Layout.fillHeight: true; width: 1; color: "#405364" }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Label { text: root.activeCategory; color: "white"; font.pixelSize: 24; font.bold: true }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: settingsContent.implicitHeight
                clip: true

                ColumnLayout {
                    id: settingsContent
                    width: parent.width
                    spacing: 14

                    Label {
                        visible: root.activeCategory === "Appearance"
                        text: "These preferences are saved for your user and applied by the desktop shell."
                        color: "#dce8ef"; wrapMode: Text.WordWrap; Layout.fillWidth: true
                    }
                    Label { visible: root.activeCategory === "Appearance"; text: "Wallpaper"; color: "white" }
                    ComboBox {
                        visible: root.activeCategory === "Appearance"
                        Layout.fillWidth: true
                        model: ["Panorama (when installed)", "Solid background"]
                        currentIndex: Math.max(0, model.indexOf(root.wallpaperMode))
                        onActivated: root.wallpaperModeSelected(currentText)
                    }
                    Label {
                        visible: root.activeCategory === "Appearance"
                        Layout.fillWidth: true
                        text: "The panorama loads only when an authorized image is installed. Otherwise the desktop uses its built-in gradient."
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }

                    CheckBox {
                        visible: root.activeCategory === "Desktop"
                        text: "Show date on desktop"
                        checked: root.showDate
                        onToggled: root.showDateSelected(checked)
                    }
                    Label {
                        visible: root.activeCategory === "Desktop"
                        Layout.fillWidth: true
                        text: "labwc currently provides the underlying window management. MineLinux workspace and window controls are still in development."
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }

                    Label { visible: root.activeCategory === "Network"; text: "NetworkManager · saved connections"; color: "#dce8ef"; font.bold: true }
                    Label { visible: root.activeCategory === "Network"; text: root.serviceText("network"); color: "#b9cbd7"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    RowLayout {
                        visible: root.activeCategory === "Network"
                        Button { text: "Wi-Fi on"; onClicked: if (root.bridge) root.bridge.setWifiEnabled(true) }
                        Button { text: "Wi-Fi off"; onClicked: if (root.bridge) root.bridge.setWifiEnabled(false) }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshServiceStatus() }
                    }
                    Label { visible: root.activeCategory === "Network"; text: "Connect to a saved NetworkManager profile. Passwords are not requested or stored here."; color: "#b9cbd7"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    ComboBox {
                        id: networkPicker; visible: root.activeCategory === "Network"; Layout.fillWidth: true
                        model: root.bridge ? root.bridge.networkConnections : []; textRole: "name"; valueRole: "uuid"
                        onActivated: root.selectedNetworkUuid = currentValue
                        Component.onCompleted: if (count > 0 && !root.selectedNetworkUuid) root.selectedNetworkUuid = valueAt(0)
                    }
                    Button { visible: root.activeCategory === "Network"; text: "Connect to selected saved network"; enabled: root.bridge && root.selectedNetworkUuid.length > 0; onClicked: root.bridge.connectNetwork(root.selectedNetworkUuid) }
                    Label { visible: root.activeCategory === "Audio"; text: "PipeWire · default output"; color: "#dce8ef"; font.bold: true }
                    Label { visible: root.activeCategory === "Audio"; text: root.serviceText("audio"); color: "#b9cbd7"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    RowLayout {
                        visible: root.activeCategory === "Audio"
                        Button { text: "Unmute"; enabled: root.bridge && root.bridge.audioStatus.available; onClicked: root.bridge.setAudioMuted(false) }
                        Button { text: "Mute"; enabled: root.bridge && root.bridge.audioStatus.available; onClicked: root.bridge.setAudioMuted(true) }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshServiceStatus() }
                    }
                    Slider {
                        id: audioVolumeSlider
                        visible: root.activeCategory === "Audio"; Layout.fillWidth: true; from: 0; to: 100
                        enabled: root.bridge && root.bridge.audioStatus.available
                        onPressedChanged: {
                            if (pressed) {
                                root.pendingAudioVolume = Math.round(value)
                                root.audioVolumePending = false
                            } else if (root.audioVolumePending && root.bridge) {
                                const requestedVolume = root.pendingAudioVolume
                                root.bridge.setAudioVolume(requestedVolume)
                                const status = root.bridge.audioStatus || {}
                                if (status.available && Math.abs(status.volume - requestedVolume) <= 1)
                                    root.audioVolumePending = false
                            }
                        }
                        onMoved: {
                            root.pendingAudioVolume = Math.round(value)
                            root.audioVolumePending = true
                        }
                    }
                    Binding {
                        target: audioVolumeSlider
                        property: "value"
                        value: root.audioVolumePending ? root.pendingAudioVolume
                                                       : (root.bridge && root.bridge.audioStatus.available ? root.bridge.audioStatus.volume : 0)
                        when: !audioVolumeSlider.pressed
                    }
                    Label { visible: root.activeCategory === "Audio"; text: root.bridge && root.bridge.audioStatus.muted ? "Output is muted" : "Output is unmuted"; color: "#b9cbd7" }
                    Label { visible: root.activeCategory === "Bluetooth"; text: "BlueZ · known devices"; color: "#dce8ef"; font.bold: true }
                    Label { visible: root.activeCategory === "Bluetooth"; text: root.serviceText("bluetooth"); color: "#b9cbd7"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    RowLayout {
                        visible: root.activeCategory === "Bluetooth"
                        Button { text: "Power on"; onClicked: if (root.bridge) root.bridge.setBluetoothEnabled(true) }
                        Button { text: "Power off"; onClicked: if (root.bridge) root.bridge.setBluetoothEnabled(false) }
                        Button { text: "Scan 15s"; onClicked: if (root.bridge) root.bridge.startBluetoothDiscovery() }
                        Button { text: "Stop scan"; onClicked: if (root.bridge) root.bridge.stopBluetoothDiscovery() }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshBluetoothDevices() }
                    }
                    ComboBox {
                        id: bluetoothPicker; visible: root.activeCategory === "Bluetooth"; Layout.fillWidth: true
                        model: root.bridge ? root.bridge.bluetoothDevices : []; textRole: "name"; valueRole: "address"
                        onActivated: root.selectedBluetoothAddress = currentValue
                        Component.onCompleted: if (count > 0 && !root.selectedBluetoothAddress) root.selectedBluetoothAddress = valueAt(0)
                    }
                    RowLayout {
                        visible: root.activeCategory === "Bluetooth"
                        Button { text: "Pair"; enabled: root.bridge && root.selectedBluetoothAddress.length > 0; onClicked: root.bridge.pairBluetoothDevice(root.selectedBluetoothAddress) }
                        Button { text: "Connect"; enabled: root.bridge && root.selectedBluetoothAddress.length > 0; onClicked: root.bridge.connectBluetoothDevice(root.selectedBluetoothAddress) }
                        Button { text: "Disconnect"; enabled: root.bridge && root.selectedBluetoothAddress.length > 0; onClicked: root.bridge.disconnectBluetoothDevice(root.selectedBluetoothAddress) }
                    }
                    Label { visible: root.activeCategory === "Display"; text: "Wayland outputs · wlr-randr"; color: "#dce8ef"; font.bold: true }
                    Label { visible: root.activeCategory === "Display"; text: root.serviceText("display"); color: "#b9cbd7"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                    ComboBox {
                        id: outputPicker; visible: root.activeCategory === "Display"; Layout.fillWidth: true
                        model: root.bridge ? root.bridge.displayOutputs : []; textRole: "name"
                        onActivated: {
                            root.selectedOutputName = currentText
                            const out = root.selectedOutput()
                            if (out) { root.selectedDisplayMode = out.currentMode; root.selectedDisplayScale = out.scale; Qt.callLater(function() { modePicker.currentIndex = Math.max(0, out.modes.indexOf(out.currentMode)); scalePicker.value = out.scale }) }
                        }
                        Component.onCompleted: if (count > 0) { root.selectedOutputName = textAt(0); const out = root.selectedOutput(); if (out) { root.selectedDisplayMode = out.currentMode; root.selectedDisplayScale = out.scale } }
                    }
                    ComboBox { id: modePicker; visible: root.activeCategory === "Display"; Layout.fillWidth: true; model: root.selectedOutput() ? root.selectedOutput().modes : []; onActivated: root.selectedDisplayMode = currentText }
                    Label { visible: root.activeCategory === "Display"; text: "Scale: " + root.selectedDisplayScale.toFixed(2) + "×"; color: "white" }
                    Slider { id: scalePicker; visible: root.activeCategory === "Display"; Layout.fillWidth: true; from: 0.5; to: 3.0; stepSize: 0.05; value: root.selectedDisplayScale; onMoved: root.selectedDisplayScale = value }
                    Button { visible: root.activeCategory === "Display"; text: "Apply for 15 seconds (confirm to keep)"; enabled: root.bridge && root.selectedOutputName.length > 0 && root.selectedDisplayMode.length > 0 && !root.bridge.displayChangePending; onClicked: root.bridge.applyDisplayConfiguration(root.selectedOutputName,root.selectedDisplayMode,root.selectedDisplayScale) }
                    Rectangle {
                        visible: root.activeCategory === "Display" && root.bridge && root.bridge.displayChangePending
                        Layout.fillWidth: true; height: 92; color: "#553d3420"; radius: 8; border.color: "#e5c98e"
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 8
                            Label { text: "Keep this display configuration? It automatically reverts after 15 seconds."; color: "#ffe8b5"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            RowLayout {
                                Button { text: "Keep changes"; onClicked: root.bridge.confirmDisplayConfiguration() }
                                Button { text: "Revert now"; onClicked: root.bridge.rollbackDisplayConfiguration() }
                            }
                        }
                    }

                    Label {
                        visible: !["Appearance", "Desktop", "Network", "Audio", "Bluetooth", "Display"].includes(root.activeCategory)
                        Layout.fillWidth: true
                        text: "This section is part of the approved MineLinux settings design. Its system integration is not implemented yet; no controls are presented as active."
                        color: "#e5c98e"; wrapMode: Text.WordWrap
                    }
                    Item { Layout.fillHeight: true; implicitHeight: 10 }
                }
            }
        }
    }
}
