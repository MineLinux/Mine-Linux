import QtQuick
import QtQuick.Controls

Item {
    id: root
    property string title: "Window"
    property string glyph: "◇"
    property Component page
    property var raiseWindow: function() {}
    signal requestClose()
    property bool maximized: false
    property real savedX: x
    property real savedY: y
    property real savedWidth: width
    property real savedHeight: height

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#202b2b"
        border.color: "#52615b"
        border.width: 1
    }
    Rectangle {
        id: titleBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 44
        radius: 8
        color: "#2a3835"
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#46534d" }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph + "  " + root.title
            color: "#edf2e9"
            font.pixelSize: 13
            font.bold: true
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Button {
                width: 28; height: 28
                text: root.maximized ? "❐" : "□"
                onClicked: root.toggleMaximized()
                Accessible.name: root.maximized ? "Restore window" : "Maximize window"
            }
            Button {
                width: 28; height: 28
                text: "×"
                onClicked: root.requestClose()
                Accessible.name: "Close " + root.title
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 72
            property real grabX: 0
            property real grabY: 0
            onPressed: { root.raiseWindow(); grabX = mouse.x; grabY = mouse.y }
            onPositionChanged: {
                if (pressed && !root.maximized) {
                    root.x += mouse.x - grabX
                    root.y += mouse.y - grabY
                }
            }
            onDoubleClicked: root.toggleMaximized()
        }
    }
    Loader {
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 1
        sourceComponent: root.page
    }
    MouseArea {
        width: 18; height: 18
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        cursorShape: Qt.SizeFDiagCursor
        property real lastX: 0
        property real lastY: 0
        onPressed: { root.raiseWindow(); lastX = mouse.x; lastY = mouse.y }
        onPositionChanged: {
            if (pressed && !root.maximized) {
                root.width = Math.max(360, root.width + mouse.x - lastX)
                root.height = Math.max(260, root.height + mouse.y - lastY)
                lastX = mouse.x; lastY = mouse.y
            }
        }
    }
    function toggleMaximized() {
        if (!root.maximized) {
            savedX = x; savedY = y; savedWidth = width; savedHeight = height
            x = 24; y = 64
            width = Math.max(500, parent.width - 48)
            height = Math.max(360, parent.height - 150)
            maximized = true
        } else {
            x = savedX; y = savedY; width = savedWidth; height = savedHeight
            maximized = false
        }
        raiseWindow()
    }
}
