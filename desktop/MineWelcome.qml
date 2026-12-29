import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

Rectangle {
    id: root
    required property QtObject theme
    anchors.fill: parent
    color: "theme.canvas"
    z: 1000

    Settings {
        id: welcomeProgress
        category: "MineWelcomeProgress"
        property int savedStep: 0
        property string savedLanguage: "English (United States)"
        property string savedKeyboard: "Default"
        property string savedTimezone: "System default"
    }

    property int step: welcomeProgress.savedStep
    property string selectedLanguage: welcomeProgress.savedLanguage
    property string selectedKeyboard: welcomeProgress.savedKeyboard
    property string selectedTimezone: welcomeProgress.savedTimezone
    signal finished()

    onStepChanged: welcomeProgress.savedStep = step
    onSelectedLanguageChanged: welcomeProgress.savedLanguage = selectedLanguage
    onSelectedKeyboardChanged: welcomeProgress.savedKeyboard = selectedKeyboard
    onSelectedTimezoneChanged: welcomeProgress.savedTimezone = selectedTimezone

    readonly property var steps: [
        { title: "Welcome to MineLinux", detail: "Let's prepare your desktop. You can change these choices later in Mine Settings." },
        { title: "Language and input", detail: "Choose the language and keyboard layout for this desktop profile." },
        { title: "Region and time", detail: "Choose the region settings you want MineLinux applications to use." },
        { title: "You're ready", detail: "Your desktop preferences will be saved locally. Network, accounts and hardware controls remain available in system settings as their integrations are completed." }
    ]

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 680)
        height: Math.min(parent.height - 36, 560)
        radius: 14
        color: "theme.surfaceRaised"
        border.color: "theme.borderStrong"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                Label { text: "MINE LINUX  /  FIRST RUN"; color: "theme.textMuted"; font.pixelSize: 11; font.letterSpacing: 1.5 }
                Item { Layout.fillWidth: true }
                Label { text: (root.step + 1) + " / " + root.steps.length; color: "theme.textPrimary" }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "theme.border" }

            Label {
                Layout.fillWidth: true
                text: root.steps[root.step].title
                color: "white"
                font.pixelSize: 27
                font.bold: true
                wrapMode: Text.WordWrap
            }
            Label {
                Layout.fillWidth: true
                text: root.steps[root.step].detail
                color: "theme.textSecondary"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14
                visible: root.step === 1
                Label { text: "Display language"; color: "white" }
                ComboBox {
                    Layout.fillWidth: true
                    model: ["English (United States)", "English (United Kingdom)", "हिन्दी", "മലയാളം", "தமிழ്", "বাংলা", "Pirate Speak (community pack)"]
                    currentIndex: Math.max(0, model.indexOf(root.selectedLanguage))
                    onActivated: root.selectedLanguage = currentText
                }
                Label { text: "Keyboard layout"; color: "white" }
                ComboBox {
                    Layout.fillWidth: true
                    model: ["Default", "English (US)", "English (UK)", "Malayalam", "Hindi", "Tamil"]
                    currentIndex: Math.max(0, model.indexOf(root.selectedKeyboard))
                    onActivated: root.selectedKeyboard = currentText
                }
                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14
                visible: root.step === 2
                Label { text: "Timezone"; color: "white" }
                ComboBox {
                    Layout.fillWidth: true
                    model: ["System default", "Asia/Kolkata", "UTC", "Europe/London", "America/New_York", "Asia/Tokyo"]
                    currentIndex: Math.max(0, model.indexOf(root.selectedTimezone))
                    onActivated: root.selectedTimezone = currentText
                }
                Label {
                    Layout.fillWidth: true
                    text: "These are saved as MineLinux desktop preferences. They do not change the system clock, locale or keyboard at this stage."
                    color: "theme.warning"
                    wrapMode: Text.WordWrap
                }
                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.step === 0 || root.step === 3
                spacing: 12
                Label {
                    Layout.fillWidth: true
                    text: root.step === 0
                          ? "A familiar world, with the freedom of Linux. This guided setup is short, can be revisited, and works offline."
                          : "Mine Welcome is complete. Optional Mine Account and cloud services are not required. Your local desktop remains usable offline."
                    color: "theme.textPrimary"
                    font.pixelSize: 16
                    wrapMode: Text.WordWrap
                }
                Item { Layout.fillHeight: true }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Button {
                    text: "Back"
                    enabled: root.step > 0
                    onClicked: root.step--
                }
                Button {
                    highlighted: true
                    text: root.step === root.steps.length - 1 ? "Finish setup" : "Continue"
                    onClicked: {
                        if (root.step === root.steps.length - 1) {
                            welcomeProgress.savedStep = 0
                            root.finished()
                        } else {
                            root.step++
                        }
                    }
                }
            }
        }
    }
}
