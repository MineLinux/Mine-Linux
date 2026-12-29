import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    Rectangle { anchors.fill: parent; color: "#172120" }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 14
        Text { text: "SYSTEM OVERVIEW"; color: "#8ea297"; font.pixelSize: 10; font.bold: true }
        Text { text: systemBridge.hostName; color: "#eff4e9"; font.pixelSize: 22; font.bold: true }
        Text { text: "Kernel " + systemBridge.kernelVersion; color: "#9aaba0"; font.pixelSize: 11 }
        GridLayout {
            columns: 2
            Layout.fillWidth: true
            columnSpacing: 12
            rowSpacing: 12
            Repeater {
                model: [
                    {label: "PROCESSOR", value: Math.round(systemBridge.cpuUsage) + "%", detail: "Current aggregate usage"},
                    {label: "MEMORY", value: root.memoryPercent + "%", detail: root.formatBytes(systemBridge.memoryUsedBytes) + " / " + root.formatBytes(systemBridge.memoryTotalBytes)},
                    {label: "ROOT STORAGE", value: root.storagePercent + "%", detail: root.formatBytes(systemBridge.storageFreeBytes) + " available"},
                    {label: "NETWORK", value: systemBridge.wifiAvailable ? (systemBridge.wifiEnabled ? "Wi-Fi on" : "Wi-Fi off") : "Unavailable", detail: "NetworkManager integration"}
                ]
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 102
                    color: "#23312d"; radius: 6; border.color: "#3b4b42"
                    Column {
                        anchors.fill: parent; anchors.margins: 12; spacing: 5
                        Text { text: modelData.label; color: "#91a397"; font.pixelSize: 9; font.bold: true }
                        Text { text: modelData.value; color: "#e8f0df"; font.pixelSize: 19; font.bold: true }
                        Text { text: modelData.detail; color: "#91a397"; font.pixelSize: 10 }
                    }
                }
            }
        }
        Text {
            text: "Metrics are read from Linux procfs and the mounted root filesystem. Missing hardware/services are shown as unavailable."
            color: "#84958a"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true
        }
        Item { Layout.fillHeight: true }
        Button { text: "Refresh readings"; onClicked: systemBridge.refresh() }
    }
    QtObject {
        id: root
        readonly property int memoryPercent: systemBridge.memoryTotalBytes > 0
            ? Math.round(systemBridge.memoryUsedBytes * 100 / systemBridge.memoryTotalBytes) : 0
        readonly property int storagePercent: systemBridge.storageTotalBytes > 0
            ? Math.round((systemBridge.storageTotalBytes - systemBridge.storageFreeBytes) * 100 / systemBridge.storageTotalBytes) : 0
        function formatBytes(bytes) {
            if (bytes <= 0) return "Unavailable"
            const units = ["B", "KiB", "MiB", "GiB", "TiB"]
            let value = bytes, unit = 0
            while (value >= 1024 && unit < units.length - 1) { value /= 1024; unit++ }
            return value.toFixed(1) + " " + units[unit]
        }
    }
}
