import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    required property QtObject theme
    color: "theme.surface"
    radius: 14
    border.color: "theme.borderStrong"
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
                color: "theme.textPrimary"
                font.pixelSize: 22
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Label { text: "LIVE SYSTEM DATA"; color: "theme.success"; font.pixelSize: 10; font.letterSpacing: 1.2 }
            ToolButton { text: "×"; onClicked: root.closeRequested() }
        }

        Label {
            Layout.fillWidth: true
            text: "Read-only hardware and memory statistics from the Linux kernel."
            color: "theme.textSecondary"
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
                color: "theme.surfaceOverlay"
                border.color: "theme.borderStrong"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "PROCESSOR"; color: "theme.textMuted"; font.pixelSize: 11; font.bold: true }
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
                            color: "theme.textSecondary"
                        }
                    }
                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: shellBridge.systemStats.cpuPercent || 0
                    }
                    Label { text: "Recent total CPU utilisation"; color: "theme.textMuted"; font.pixelSize: 11 }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 145
                radius: 10
                color: "theme.surfaceOverlay"
                border.color: "theme.borderStrong"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "MEMORY"; color: "theme.textMuted"; font.pixelSize: 11; font.bold: true }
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
                            color: "theme.textSecondary"
                        }
                    }
                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: shellBridge.systemStats.memoryPercent || 0
                    }
                    Label { text: "Used memory / total physical memory"; color: "theme.textMuted"; font.pixelSize: 11 }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 105
                radius: 10
                color: "theme.surfaceOverlay"
                border.color: "theme.borderStrong"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    Label { text: "SYSTEM UPTIME"; color: "theme.textMuted"; font.pixelSize: 11; font.bold: true }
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
                color: "theme.textMuted"
                font.pixelSize: 11
            }
            Item { Layout.fillWidth: true }
            Button { text: "Refresh now"; onClicked: shellBridge.refreshSystemStats() }
        }
    }
}
