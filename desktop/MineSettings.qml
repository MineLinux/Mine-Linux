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
        return bridge ? (bridge.serviceStatus[key] || "Waiting for service status…")
                      : "System integration is unavailable."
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

                    Label {
                        visible: root.activeCategory === "Network"
                        text: "NetworkManager · live command status"
                        color: "#dce8ef"; font.bold: true
                    }
                    Label {
                        visible: root.activeCategory === "Network"
                        Layout.fillWidth: true
                        text: root.serviceText("network")
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        visible: root.activeCategory === "Network"
                        Button { text: "Enable Wi-Fi"; onClicked: if (root.bridge) root.bridge.setWifiEnabled(true) }
                        Button { text: "Disable Wi-Fi"; onClicked: if (root.bridge) root.bridge.setWifiEnabled(false) }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshServiceStatus() }
                    }
                    Label {
                        visible: root.activeCategory === "Network"
                        text: "These controls change the NetworkManager Wi-Fi radio setting. They do not connect to or forget a network."
                        color: "#b9cbd7"; wrapMode: Text.WordWrap; Layout.fillWidth: true
                    }

                    Label {
                        visible: root.activeCategory === "Audio"
                        text: "PipeWire · default output device"
                        color: "#dce8ef"; font.bold: true
                    }
                    Label {
                        visible: root.activeCategory === "Audio"
                        Layout.fillWidth: true
                        text: root.serviceText("audio")
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        visible: root.activeCategory === "Audio"
                        Button { text: "Unmute"; onClicked: if (root.bridge) root.bridge.setAudioMuted(false) }
                        Button { text: "Mute"; onClicked: if (root.bridge) root.bridge.setAudioMuted(true) }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshServiceStatus() }
                    }
                    Label { visible: root.activeCategory === "Audio"; text: "Output volume"; color: "white" }
                    Slider {
                        visible: root.activeCategory === "Audio"
                        Layout.fillWidth: true
                        from: 0; to: 100; value: 50
                        onPressedChanged: if (!pressed && root.bridge) root.bridge.setAudioVolume(Math.round(value))
                    }
                    Label {
                        visible: root.activeCategory === "Audio"
                        text: "Volume is applied to the current default PipeWire output. The slider starts at 50% and does not read or restore the current volume yet."
                        color: "#b9cbd7"; wrapMode: Text.WordWrap; Layout.fillWidth: true
                    }

                    Label { visible: root.activeCategory === "Bluetooth"; text: "BlueZ · Bluetooth controller"; color: "#dce8ef"; font.bold: true }
                    Label {
                        visible: root.activeCategory === "Bluetooth"
                        Layout.fillWidth: true
                        text: root.serviceText("bluetooth")
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        visible: root.activeCategory === "Bluetooth"
                        Button { text: "Power on"; onClicked: if (root.bridge) root.bridge.setBluetoothEnabled(true) }
                        Button { text: "Power off"; onClicked: if (root.bridge) root.bridge.setBluetoothEnabled(false) }
                        Button { text: "Refresh"; onClicked: if (root.bridge) root.bridge.refreshServiceStatus() }
                    }

                    Label { visible: root.activeCategory === "Display"; text: "Wayland display outputs · wlr-randr"; color: "#dce8ef"; font.bold: true }
                    Label {
                        visible: root.activeCategory === "Display"
                        Layout.fillWidth: true
                        text: root.serviceText("display")
                        color: "#b9cbd7"; wrapMode: Text.WordWrap
                    }
                    Button {
                        visible: root.activeCategory === "Display"
                        text: "Refresh display information"
                        onClicked: if (root.bridge) root.bridge.refreshServiceStatus()
                    }
                    Label {
                        visible: root.activeCategory === "Display"
                        Layout.fillWidth: true
                        text: "Display detection is read-only in this build. Resolution, scale and output power controls will be enabled only with validated output selection and recovery safeguards."
                        color: "#e5c98e"; wrapMode: Text.WordWrap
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
