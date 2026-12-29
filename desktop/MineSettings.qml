import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

Rectangle {
    id: root
    color: "#e914202b"
    radius: 12
    border.color: "#7893a7"
    border.width: 1

    property string activeCategory: "Appearance"
    property bool compactMode: false
    signal closeRequested()

    Settings {
        id: preferences
        category: "DesktopPreferences"
        property string wallpaperMode: "Panorama (when installed)"
        property real uiScale: 1.0
        property bool reducedMotion: false
        property bool showDate: true
    }

    readonly property var categories: [
        { name: "Appearance", glyph: "▧", note: "Theme, wallpaper and visual preferences" },
        { name: "Desktop", glyph: "▦", note: "Launcher, hotbar and workspace preferences" },
        { name: "Display", glyph: "▣", note: "Monitor configuration integration pending" },
        { name: "Audio", glyph: "♫", note: "PipeWire controls integration pending" },
        { name: "Network", glyph: "◉", note: "NetworkManager controls integration pending" },
        { name: "Bluetooth", glyph: "ᛒ", note: "BlueZ controls integration pending" },
        { name: "Power", glyph: "ϟ", note: "Power profile integration pending" },
        { name: "Users", glyph: "♙", note: "Local account management integration pending" },
        { name: "Language", glyph: "文", note: "System locale integration pending" },
        { name: "Accessibility", glyph: "◐", note: "Assistive technology integration pending" },
        { name: "Security", glyph: "⬡", note: "Security status integration pending" },
        { name: "Maintenance", glyph: "↻", note: "Updates, backup and recovery tools" },
        { name: "Account & Cloud", glyph: "◇", note: "Optional Mine Account and provider links" }
    ]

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
            TextField {
                id: categorySearch
                Layout.fillWidth: true
                placeholderText: "Find a setting"
            }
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

            Label {
                text: root.activeCategory
                color: "white"
                font.pixelSize: 24
                font.bold: true
            }
            Label {
                Layout.fillWidth: true
                text: {
                    const entry = root.categories.find(category => category.name === root.activeCategory)
                    return entry ? entry.note : ""
                }
                color: "#b9cbd7"
                wrapMode: Text.WordWrap
            }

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
                        text: "Desktop preferences are stored for this user. System-wide controls will request authorization when their service integrations are available."
                        color: "#dce8ef"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    Label { visible: root.activeCategory === "Appearance"; text: "Wallpaper source"; color: "white" }
                    ComboBox {
                        visible: root.activeCategory === "Appearance"
                        Layout.fillWidth: true
                        model: ["Panorama (when installed)", "System wallpaper", "Solid background"]
                        currentIndex: Math.max(0, model.indexOf(preferences.wallpaperMode))
                        onActivated: preferences.wallpaperMode = currentText
                    }
                    Label { visible: root.activeCategory === "Appearance"; text: "Interface scale"; color: "white" }
                    Slider {
                        visible: root.activeCategory === "Appearance"
                        Layout.fillWidth: true
                        from: 0.8
                        to: 1.5
                        stepSize: 0.05
                        value: preferences.uiScale
                        onMoved: preferences.uiScale = value
                    }
                    Label {
                        visible: root.activeCategory === "Appearance"
                        text: Math.round(preferences.uiScale * 100) + "%"
                        color: "#c1d0da"
                    }
                    CheckBox {
                        visible: root.activeCategory === "Appearance" || root.activeCategory === "Accessibility"
                        text: "Reduce interface motion"
                        checked: preferences.reducedMotion
                        onToggled: preferences.reducedMotion = checked
                    }
                    CheckBox {
                        visible: root.activeCategory === "Desktop"
                        text: "Show date on desktop"
                        checked: preferences.showDate
                        onToggled: preferences.showDate = checked
                    }
                    Label {
                        visible: root.activeCategory !== "Appearance" && root.activeCategory !== "Desktop" && root.activeCategory !== "Accessibility"
                        Layout.fillWidth: true
                        text: "This section is part of the approved MineLinux settings design. Its system service connection is not implemented yet; no controls are presented as active until they can safely apply and verify a real system change."
                        color: "#e5c98e"
                        wrapMode: Text.WordWrap
                    }
                    Label {
                        visible: root.activeCategory === "Desktop"
                        Layout.fillWidth: true
                        text: "Window management and workspace behavior are currently provided by labwc. Full MineLinux controls will be added after the compositor integration is available."
                        color: "#b9cbd7"
                        wrapMode: Text.WordWrap
                    }
                    Item { Layout.fillHeight: true; implicitHeight: 10 }
                }
            }
        }
    }
}
