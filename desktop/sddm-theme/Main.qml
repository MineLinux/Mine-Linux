import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root

    // SDDM injects these three objects as context properties.
    // Capture them once so the rest of the theme uses qualified references.
    // qmllint disable unqualified
    property var sddmApi: sddm
    property var usersModel: userModel
    property var sessionsModel: sessionModel
    // qmllint enable unqualified
    anchors.fill: parent
    color: "#101820"

    property string loginMessage: "Choose your world. Sign in to continue."
    property bool authenticating: false

    Connections {
        target: root.sddmApi
        function onLoginFailed() {
            root.authenticating = false
            root.loginMessage = "Login failed. Check your username and password."
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
        function onInformationMessage(message) {
            root.loginMessage = message
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#182b35" }
            GradientStop { position: 0.55; color: "#243b32" }
            GradientStop { position: 1.0; color: "#111820" }
        }
    }

    // Original geometric landscape; no Minecraft textures, fonts, logos or sounds.
    Item {
        anchors.fill: parent
        opacity: 0.34
        Rectangle { x: 0; y: parent.height * 0.58; width: parent.width; height: parent.height * 0.42; color: "#152b25" }
        Repeater {
            model: 16
            Rectangle {
                required property int index
                width: 90 + (index % 3) * 28
                height: 120 + (index % 4) * 34
                x: index * 92 - 35
                y: parent.height * 0.58 - height + (index % 3) * 28
                color: index % 2 ? "#315b43" : "#284a3b"
            }
        }
        Rectangle { x: parent.width * 0.12; y: parent.height * 0.2; width: 88; height: 88; color: "#c8d9a2"; radius: 44; opacity: 0.75 }
    }

    Column {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 420)
        spacing: 18

        Rectangle {
            width: 112
            height: 12
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#82b875"
            radius: 2
        }

        Text {
            width: parent.width
            text: "M I N E L I N U X"
            color: "#f4f2df"
            font.pixelSize: 30
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            width: parent.width
            text: "A world of your own."
            color: "#c9d6c5"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
        }

        Rectangle {
            width: parent.width
            height: 1
            color: "#78917d"
            opacity: 0.65
        }

        ComboBox {
            id: userSelector
            width: parent.width
            model: root.usersModel
            textRole: "name"
            currentIndex: root.usersModel.lastIndex >= 0 ? root.usersModel.lastIndex : 0
            onActivated: usernameField.text = currentText
        }

        TextField {
            id: usernameField
            width: parent.width
            height: 52
            placeholderText: "Username"
            color: "#f4f2df"
            placeholderTextColor: "#aab8a8"
            selectionColor: "#82b875"
            leftPadding: 16
            background: Rectangle { color: "#18231f"; border.color: "#78917d"; border.width: 2; radius: 3 }
            onAccepted: passwordField.forceActiveFocus()
        }

        ComboBox {
            id: sessionSelector
            width: parent.width
            model: root.sessionsModel
            textRole: "name"
            currentIndex: root.sessionsModel.lastIndex >= 0 ? root.sessionsModel.lastIndex : 0
        }

        TextField {
            id: passwordField
            width: parent.width
            height: 52
            placeholderText: "Password"
            echoMode: TextInput.Password
            color: "#f4f2df"
            placeholderTextColor: "#aab8a8"
            selectionColor: "#82b875"
            leftPadding: 16
            background: Rectangle { color: "#18231f"; border.color: "#78917d"; border.width: 2; radius: 3 }
            onAccepted: {
                // The temporary live account is passwordless by design. Route
                // Enter to the explicit live-session action instead of the
                // ordinary credential-login button.
                if (usernameField.text.trim() === "mine-live")
                    liveButton.clicked()
                else
                    loginButton.clicked()
            }
        }

        Button {
            id: liveButton
            width: parent.width
            height: 48
            text: "Try MineLinux (Live)"
            enabled: !root.authenticating && sessionSelector.currentIndex >= 0
            onClicked: {
                if (root.authenticating)
                    return
                root.authenticating = true
                root.loginMessage = "Starting the temporary live session..."
                root.sddmApi.login("mine-live", "", sessionSelector.currentIndex)
            }
            background: Rectangle {
                color: liveButton.down ? "#263f32" : "#1c3028"
                border.color: "#82b875"
                border.width: 2
                radius: 3
            }
            contentItem: Text {
                text: liveButton.text
                color: "#dcebd5"
                font.pixelSize: 15
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            id: loginButton
            width: parent.width
            height: 54
            enabled: !root.authenticating && usernameField.text.trim().length > 0 && sessionSelector.currentIndex >= 0
            text: root.authenticating ? "Entering world..." : "Enter world"
            onClicked: {
                if (!usernameField.text.trim().length || root.authenticating || sessionSelector.currentIndex < 0)
                    return
                root.authenticating = true
                root.loginMessage = "Authenticating..."
                root.sddmApi.login(usernameField.text.trim(), passwordField.text, sessionSelector.currentIndex)
            }
            background: Rectangle {
                color: loginButton.enabled ? (loginButton.down ? "#527b4d" : "#6f9e62") : "#536052"
                border.color: "#b8d2a6"
                border.width: 2
                radius: 3
            }
            contentItem: Text {
                text: loginButton.text
                color: "#101820"
                font.pixelSize: 17
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Text {
            width: parent.width
            text: root.loginMessage
            color: "#d9e4d1"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }

    Component.onCompleted: {
        if (userSelector.currentIndex >= 0)
            usernameField.text = userSelector.currentText
        // The live environment is the safe default action on installation media.
        // Keep it focused so keyboard-only users and automated boot tests can
        // explicitly start the temporary session without entering credentials.
        Qt.callLater(function() {
            liveButton.forceActiveFocus()
        })
    }
}
