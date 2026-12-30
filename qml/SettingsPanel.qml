import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    id: root
    property var preferences
    property string selectedCategory: "Appearance"
    Rectangle { anchors.fill: parent; color: "#172120" }
    RowLayout {
        anchors.fill: parent; anchors.margins: 14; spacing: 14
        Rectangle {
            Layout.preferredWidth: 178; Layout.fillHeight: true
            color: "#202d2a"; radius: 6
            Column {
                anchors.fill: parent; anchors.margins: 10; spacing: 5
                Text { text: "INVENTORY"; color: "#8ea297"; font.pixelSize: 10; font.bold: true }
                Repeater {
                    model: ["Appearance", "Desktop", "Accessibility", "About"]
                    delegate: Button { width: 158; height: 38; text: modelData; onClicked: root.selectedCategory = modelData }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            Text { text: root.selectedCategory; color: "#eff4e9"; font.pixelSize: 23; font.bold: true }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#34443e" }
            StackLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                currentIndex: root.selectedCategory === "Appearance" ? 0
                    : root.selectedCategory === "Desktop" ? 1
                    : root.selectedCategory === "Accessibility" ? 2 : 3
                ColumnLayout {
                    spacing: 12
                    Text { text: "Personalize your world"; color: "#aab9ad"; font.pixelSize: 13 }
                    RowLayout {
                        Text { text: "Accent color"; color: "#edf2e9"; Layout.fillWidth: true }
                        Repeater {
                            model: ["#91c83e", "#d6a84d", "#65b7c2", "#c68ad6"]
                            delegate: Button {
                                width: 28; height: 28
                                Accessible.name: "Set accent color " + modelData
                                onClicked: root.preferences.accent = modelData
                                background: Rectangle {
                                    radius: 4; color: modelData
                                    border.width: root.preferences.accent === modelData ? 3 : 1
                                    border.color: "#edf2e9"
                                }
                            }
                        }
                    }
                    Text { text: "MineLinux uses original artwork. Protected game textures and panorama assets are not bundled."; color: "#84958a"; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 11 }
                }
                ColumnLayout {
                    spacing: 12
                    Text { text: "Desktop behavior"; color: "#aab9ad"; font.pixelSize: 13 }
                    Switch { text: "Show desktop widgets"; checked: root.preferences.showWidgets; onToggled: root.preferences.showWidgets = checked }
                    Switch { text: "Show achievement-style notices"; checked: root.preferences.achievementNotices; onToggled: root.preferences.achievementNotices = checked }
                    Text { text: "Preferences are saved for the current user and restored on the next session."; color: "#84958a"; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 11 }
                }
                ColumnLayout {
                    spacing: 12
                    Text { text: "Accessibility status"; color: "#aab9ad"; font.pixelSize: 13 }
                    Text { text: "The shell exposes keyboard shortcuts and accessible names for its primary controls. Reduced-motion, scaling, high-contrast and screen-reader qualification are not yet complete; this page does not present unimplemented switches."; color: "#dce6dc"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                }
                ColumnLayout {
                    spacing: 8
                    Text { text: "MineLinux Desktop Environment"; color: "#eff4e9"; font.pixelSize: 16; font.bold: true }
                    Text { text: "Development build 0.3.0"; color: "#aab9ad" }
                    Text { text: "Qt 6 / QML · Wayland · labwc"; color: "#aab9ad" }
                    Text { text: "This is the first desktop engineering slice, not a release-ready operating system."; color: "#d6a84d"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                }
            }
        }
    }
}