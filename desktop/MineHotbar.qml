import QtQuick
import QtQuick.Controls

Item {
    id: root
    property var bridge
    property var pinnedDesktopIds: []
    signal startRequested()
    signal launchFailed(string applicationName)
    function applicationFor(desktopId) {
        if (!bridge || !desktopId) return null
        const apps = bridge.applications
        for (let i = 0; i < apps.length; ++i)
            if (apps[i].id === desktopId) return apps[i]
        return null
    }
    Row {
        anchors.fill: parent
        spacing: 8
        ToolButton {
            id: startButton
            width: root.height
            height: root.height
            padding: 5
            Accessible.name: "Open MineLinux inventory"
            ToolTip.visible: hovered
            ToolTip.text: "Inventory"
            ToolTip.delay: 350
            background: Rectangle {
                color: startButton.down ? "#344b3a" : startButton.hovered ? "#2b3e31" : "#18251e"
                border.color: startButton.activeFocus ? MineTheme.success : "#9aab91"
                border.width: startButton.activeFocus ? 2 : 1
                radius: 3
            }
            contentItem: Grid {
                columns: 3
                rows: 3
                spacing: 3
                anchors.centerIn: parent
                Repeater {
                    model: 9
                    Rectangle {
                        width: Math.max(3, root.height * 0.105)
                        height: width
                        color: "#d7e6d0"
                        border.color: "#17251b"
                        border.width: 1
                    }
                }
            }
            onClicked: root.startRequested()
        }
        Item {
            id: slotsSurface
            width: root.width - startButton.width - 8
            height: root.height
            Image {
                anchors.fill: parent
                source: "file:///usr/share/minelinux/assets/mine-hotbar.svg"
                fillMode: Image.Stretch
                asynchronous: true
                cache: true
            }
            Repeater {
                model: 9
                delegate: ToolButton {
                    required property int index
                    property string desktopId: index < root.pinnedDesktopIds.length ? root.pinnedDesktopIds[index] : ""
                    property var application: root.applicationFor(desktopId)
                    x: slotsSurface.width * index / 9
                    width: slotsSurface.width / 9
                    height: slotsSurface.height
                    padding: 4
                    enabled: desktopId.length > 0 && application !== null
                    icon.name: application && application.icon && !application.icon.startsWith("/") ? application.icon : ""
                    icon.source: application && application.icon && application.icon.startsWith("/") ? "file://" + application.icon : ""
                    icon.width: Math.min(width * 0.68, height * 0.68)
                    icon.height: icon.width
                    display: AbstractButton.IconOnly
                    Accessible.name: application ? application.name : "Empty hotbar slot " + (index + 1)
                    ToolTip.visible: hovered
                    ToolTip.text: application ? application.name : "Empty slot"
                    ToolTip.delay: 350
                    background: Rectangle {
                        color: parent.down ? "#557f9bb0" : parent.hovered ? "#337f9bb0" : "transparent"
                        radius: 2
                        border.width: parent.activeFocus ? 2 : 0
                        border.color: MineTheme.textPrimary
                    }
                    onClicked: {
                        if (root.bridge && desktopId.length && !root.bridge.launchDesktopEntry(desktopId))
                            root.launchFailed(application ? application.name : desktopId)
                    }
                }
            }
        }
    }
}
