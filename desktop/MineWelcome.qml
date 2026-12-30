import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings

Rectangle {
    id: root
    anchors.fill: parent
    color: "#e6101821"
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
    property var bridge
    property string applyStatus: ""
    signal finished()

    function systemLocale() {
        switch (selectedLanguage) {
        case "English (United Kingdom)": return "en_GB.UTF-8"
        case "हिन्दी": return "hi_IN.UTF-8"
        case "മലയാളം": return "ml_IN.UTF-8"
        case "தமிழ்": return "ta_IN.UTF-8"
        case "বাংলা": return "bn_IN.UTF-8"
        default: return "en_US.UTF-8"
        }
    }

    function systemKeymap() {
        switch (selectedKeyboard) {
        case "English (UK)": return "uk"
        case "Malayalam":
        case "Hindi":
        case "Tamil": return "in"
        default: return "us"
        }
    }

    Connections {
        target: root.bridge
        function onWelcomeSettingsStatusChanged() {
            root.applyStatus = root.bridge.welcomeSettingsStatus
            if (root.applyStatus === "System settings applied.") {
                welcomeProgress.savedStep = 0
                root.finished()
            }
        }
    }

    onStepChanged: welcomeProgress.savedStep = step
    onSelectedLanguageChanged: welcomeProgress.savedLanguage = selectedLanguage
    onSelectedKeyboardChanged: welcomeProgress.savedKeyboard = selectedKeyboard
    onSelectedTimezoneChanged: welcomeProgress.savedTimezone = selectedTimezone

    readonly property var steps: [
        { title: "Welcome to MineLinux", detail: "Let's prepare your desktop. You can change these choices later in Mine Settings." },
        { title: "Language and input", detail: "Choose the language and keyboard layout for this desktop profile." },
        { title: "Region and time", detail: "Choose the region settings you want MineLinux applications to use." },
        { title: "You're ready", detail: "Apply your language, keyboard and timezone to the system. MineLinux will request authorization for these limited settings." }
    ]

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 680)
        height: Math.min(parent.height - 36, 560)
        radius: 14
        color: "#f01b2935"
        border.color: "#7893a7"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                Label { text: "MINE LINUX  /  FIRST RUN"; color: "#9eb5c6"; font.pixelSize: 11; font.letterSpacing: 1.5 }
                Item { Layout.fillWidth: true }
                Label { text: (root.step + 1) + " / " + root.steps.length; color: "#dce8ef" }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#405364" }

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
                color: "#c1d0da"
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
                    text: "These choices are applied to the system when you finish setup: locale, console and Wayland keyboard layout, and timezone."
                    color: "#e5c98e"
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
                          : (root.applyStatus.length > 0 ? root.applyStatus : (root.selectedLanguage === "Pirate Speak (community pack)" ? "Pirate Speak needs its optional community language pack. The system locale will use English until that pack is installed." : "Your selected language, keyboard and timezone will be applied with system authorization."))
                    color: root.applyStatus.startsWith("Settings were not applied") || root.applyStatus.startsWith("System integration") ? "#e5c98e" : "#dce8ef"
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
                    text: root.step === root.steps.length - 1 ? "Apply settings & finish" : "Continue"
                    enabled: root.step !== root.steps.length - 1 || root.applyStatus !== "Applying system settings; approve the system prompt if requested."
                    onClicked: {
                        if (root.step === root.steps.length - 1) {
                            if (!root.bridge) {
                                root.applyStatus = "System integration is unavailable. Your choices have not been applied."
                                return
                            }
                            root.applyStatus = "Applying system settings; approve the system prompt if requested."
                            root.bridge.applyWelcomeSettings(root.systemLocale(), root.systemKeymap(), root.selectedTimezone)
                        } else {
                            root.step++
                        }
                    }
                }
            }
        }
    }
}
