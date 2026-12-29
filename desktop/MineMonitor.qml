import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#f016222d"
    radius: 14
    border.color: "#7893a7"
    border.width: 1

    signal closeRequested()

    function formatUptime(seconds) {
        const days = Math.floor(seconds / 86400)
        const hours = Math.floor((seconds % 86400) / 3600)
        const minutes = Math.floor((seconds % 3600) / 60)
        if (days > 0)
            return days + "d " + hours + "h " + minutes + "m"
        if (hours > 0)
            return hours + "h " + minutes + "m"
        return minutes + "m"
    }

    Timer {
        interval: 2000
        running: root.visible
        repeat: true
        onTriggered: shellBridge.refreshSystemStats()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "MINE MONITOR"
                color: "#ffffff"
                font.pixelSize: 22
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Label { text: "LIVE SYSTEM DATA"; color: "#8fb7a2"; font.pixelSize: 10; font.letterSpacing: 1.2 }
            ToolButton { text: "×"; onClicked: root.closeRequested() }
        }

        Label {
            Layout.fillWidth: true
            text: "Read-only hardware and memory statistics from the Linux kernel."
            color: "#b9cbd7"
            wrapMode: Text.WordWrap
        }

        GridLayout {
            Layout.fillWidth: true
            columns: width > 650 ? 2 : 1
            rowSpacing: 12
            columnSpacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 145
                radius: 10
                color: "#a5223442"
                border.color: "#4d6678"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "PROCESSOR"; color: "#9eb5c6"; font.pixelSize: 11; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: (shellBridge.systemStats.cpuPercent || 0) + "%"
                            color: "white"
                            font.pixelSize: 30
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Label {
                            text: (shellBridge.systemStats.logicalCores || 1) + " logical cores"
                            color: "#b9cbd7"
                        }
                    }
                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: shellBridge.systemStats.cpuPercent || 0
                    }
                    Label { text: "Recent total CPU utilisation"; color: "#9eb5c6"; font.pixelSize: 11 }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 145
                radius: 10
                color: "#a5223442"
                border.color: "#4d6678"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "MEMORY"; color: "#9eb5c6"; font.pixelSize: 11; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: (shellBridge.systemStats.memoryPercent || 0) + "%"
                            color: "white"
                            font.pixelSize: 30
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Label {
                            text: Math.round((shellBridge.systemStats.memoryUsedMiB || 0) / 1024 * 10) / 10
                                  + " / "
                                  + Math.round((shellBridge.systemStats.memoryTotalMiB || 0) / 1024 * 10) / 10
                                  + " GiB"
                            color: "#b9cbd7"
                        }
                    }
                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: shellBridge.systemStats.memoryPercent || 0
                    }
                    Label { text: "Used memory / total physical memory"; color: "#9eb5c6"; font.pixelSize: 11 }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 105
                radius: 10
                color: "#a5223442"
                border.color: "#4d6678"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "SYSTEM UPTIME"; color: "#9eb5c6"; font.pixelSize: 11; font.bold: true }
                    Label {
                        text: root.formatUptime(shellBridge.systemStats.uptimeSeconds || 0)
                        color: "white"
                        font.pixelSize: 25
                        font.bold: true
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "Updates every 2 seconds · no elevated permissions required"
                color: "#8fa4b2"
                font.pixelSize: 11
            }
            Item { Layout.fillWidth: true }
            Button { text: "Refresh now"; onClicked: shellBridge.refreshSystemStats() }
        }
    }
}
