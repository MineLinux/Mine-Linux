import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property var preferences
    property string selectedCategory: "Appearance"
    Rectangle { anchors.fill: parent; color: "#172120" }
    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 14
        Rectangle {
            Layout.preferredWidth: 178
            Layout.fillHeight: true
            color: "#202d2a"
            radius: 6
            Column {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 5
                Text { text: "INVENTORY"; color: "#8ea297"; font.pixelSize: 10; font.bold: true }
                Repeater {
                    model: ["Appearance", "Desktop", "Accessibility", "About"]
                    delegate: Button {
                        width: 158; height: 38
                        text: modelData
                        onClicked: root.selectedCategory = modelData
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Text { text: root.selectedCategory; color: "#eff4e9"; font.pixelSize: 23; font.bold: true }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#34443e" }
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: root.selectedCategory === "Appearance" ? 0
                    : root.selectedCategory === "Desktop" ? 1
                    : root.selectedCategory === "Accessibility" ? 2 : 3
                ColumnLayout {
                    spacing: 12
                    Text { text: "Personalize your world"; color: "#aab9ad"; font.pixelSize: 13 }
                    RowLayout {
                        Text { text: "Interface scale"; color: "#edf2e9"; Layout.fillWidth: true }
                        Slider {
                            from: 0.85; to: 1.25; stepSize: 0.05
                            value: root.preferences.uiScale
                            onMoved: root.preferences.uiScale = value
                            Accessible.name: "Interface scale"
                        }
                        Text { text: Math.round(root.preferences.uiScale * 100) + "%"; color: "#b9c9b9"; width: 42 }
                    }
                    RowLayout {
                        Text { text: "Accent color"; color: "#edf2e9"; Layout.fillWidth: true }
                        Repeater {
                            model: ["#91c83e", "#d6a84d", "#65b7c2", "#c68ad6"]
                            delegate: Rectangle {
                                width: 28; height: 28; radius: 4
                                color: modelData
                                border.width: root.preferences.accent === modelData ? 3 : 1
                                border.color: "#edf2e9"
                                MouseArea { anchors.fill: parent; onClicked: root.preferences.accent = modelData }
                            }
                        }
                    }
                    Text {
                        text: "Original MineLinux artwork is used here. Protected game textures are not bundled."
                        color: "#84958a"; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 11
                    }
                }
                ColumnLayout {
                    spacing: 12
                    Text { text: "Desktop behavior"; color: "#aab9ad"; font.pixelSize: 13 }
                    Switch {
                        text: "Show desktop widgets"
                        checked: root.preferences.showWidgets
                        onToggled: root.preferences.showWidgets = checked
                    }
                    Switch {
                        text: "Show achievement-style notices"
                        checked: root.preferences.achievementNotices
                        onToggled: root.preferences.achievementNotices = checked
                    }
                    Text {
                        text: "System-service controls report unavailable integrations instead of simulating device state."
                        color: "#84958a"; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 11
                    }
                }
                ColumnLayout {
                    spacing: 12
                    Text { text: "Comfort and access"; color: "#aab9ad"; font.pixelSize: 13 }
                    Switch {
                        text: "Reduce motion"
                        checked: root.preferences.reducedMotion
                        onToggled: root.preferences.reducedMotion = checked
                    }
                    Switch {
                        text: "High contrast surfaces"
                        checked: root.preferences.highContrast
                        onToggled: root.preferences.highContrast = checked
                    }
                    Text {
                        text: "Keyboard focus remains visible. Additional screen-reader and translated-layout qualification is still required."
                        color: "#84958a"; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 11
                    }
                }
                ColumnLayout {
                    spacing: 8
                    Text { text: "MineLinux Desktop"; color: "#eff4e9"; font.pixelSize: 16; font.bold: true }
                    Text { text: "Development build 0.1.0"; color: "#aab9ad" }
                    Text { text: "Qt 6 / QML · Wayland · labwc"; color: "#aab9ad" }
                    Text {
                        text: "This is the first desktop engineering slice, not a release-ready operating system."
                        color: "#d6a84d"; wrapMode: Text.WordWrap; Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
