import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings
import MineLinux.Models 1.0

Rectangle {
    id: root
    property var bridge
    signal closeRequested()
    signal pinnedApplicationsChanged(var desktopIds)
    signal hotbarFull()
    signal launchFailed(string applicationName)
    property var pinnedDesktopIds: []
    property string selectedDesktopId: ""
    property string selectedName: ""
    property string selectedIcon: ""
    property string selectedComment: ""
    property string selectedGenericName: ""
    property string category: "All"

    radius: MineTheme.radiusLarge
    color: MineTheme.surface
    border.color: MineTheme.borderStrong
    border.width: 2
    visible: false
    focus: visible

    Settings {
        id: inventorySettings
        category: "MineInventory"
        property var favoriteIds: []
        property var recentIds: []
    }

    ApplicationFilterModel {
        id: filteredApplications
        sourceModel: root.bridge ? root.bridge.applicationModel : null
        sortRole: 258
        sortOrder: Qt.AscendingOrder
    }

    function applyFilters() {
        filteredApplications.searchText = searchField.text
        if (root.category === "Favorites") {
            filteredApplications.category = "All"
            filteredApplications.restrictToAllowedIds = true
            filteredApplications.allowedDesktopIds = inventorySettings.favoriteIds
        } else if (root.category === "Recently Used") {
            filteredApplications.category = "All"
            filteredApplications.restrictToAllowedIds = true
            filteredApplications.allowedDesktopIds = inventorySettings.recentIds
        } else {
            filteredApplications.restrictToAllowedIds = false
            filteredApplications.allowedDesktopIds = []
            filteredApplications.category = root.category
        }
        appGrid.currentIndex = -1
        if (appGrid.count > 0) {
            appGrid.currentIndex = 0
        } else {
            root.selectedDesktopId = ""
            root.selectedName = ""
            root.selectedIcon = ""
            root.selectedGenericName = ""
            root.selectedComment = ""
        }
    }

    function syncCurrentSelection() {
        if (appGrid.currentItem)
            selectApplication(appGrid.currentItem.desktopId, appGrid.currentItem.displayName,
                              appGrid.currentItem.iconName, appGrid.currentItem.genericName,
                              appGrid.currentItem.comment)
    }

    function selectApplication(id, name, icon, genericName, comment) {
        selectedDesktopId = id
        selectedName = name
        selectedIcon = icon
        selectedGenericName = genericName
        selectedComment = comment
    }

    function toggleFavorite() {
        if (!selectedDesktopId.length) return
        var ids = inventorySettings.favoriteIds.slice()
        var index = ids.indexOf(selectedDesktopId)
        if (index >= 0) ids.splice(index, 1)
        else ids.push(selectedDesktopId)
        inventorySettings.favoriteIds = ids
        applyFilters()
    }

    function togglePinned() {
        if (!selectedDesktopId.length) return
        var ids = pinnedDesktopIds.slice()
        var index = ids.indexOf(selectedDesktopId)
        if (index >= 0) ids.splice(index, 1)
        else {
            if (ids.length >= 9) { hotbarFull(); return }
            ids.push(selectedDesktopId)
        }
        pinnedApplicationsChanged(ids)
    }

    function launchSelected() {
        if (!selectedDesktopId.length || !bridge) return
        if (!bridge.launchDesktopEntry(selectedDesktopId)) {
            launchFailed(selectedName)
            return
        }
        var ids = inventorySettings.recentIds.slice()
        ids = ids.filter(function(id) { return id !== selectedDesktopId })
        ids.unshift(selectedDesktopId)
        inventorySettings.recentIds = ids.slice(0, 24)
        closeRequested()
    }

    onVisibleChanged: {
        if (visible && bridge) {
            bridge.refreshApplications()
            applyFilters()
            searchField.forceActiveFocus()
        }
    }
    onCategoryChanged: { if (searchField) applyFilters() }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "MINE INVENTORY"
                color: MineTheme.success
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 1.2
            }
            Item { Layout.fillWidth: true }
            Label {
                text: appGrid.count + " APPLICATIONS"
                color: MineTheme.textMuted
                font.pixelSize: 10
            }
            ToolButton {
                text: "×"
                Accessible.name: "Close inventory"
                onClicked: root.closeRequested()
            }
        }

        Label {
            text: "Inventory"
            color: MineTheme.textPrimary
            font.pixelSize: 25
            font.bold: true
        }
        Label {
            text: "Installed applications and tools in this world"
            color: MineTheme.textSecondary
            font.pixelSize: 12
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            Frame {
                Layout.preferredWidth: 160
                Layout.fillHeight: true
                background: Rectangle { color: "#1d2a24"; border.color: MineTheme.borderSubtle; radius: 5 }
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 5
                    Label { text: "COLLECTIONS"; color: MineTheme.success; font.pixelSize: 10; font.bold: true }
                    Repeater {
                        model: [
                            { title: "All", value: "All" },
                            { title: "Files", value: "Utility" },
                            { title: "Internet", value: "Network" },
                            { title: "System", value: "System" },
                            { title: "Development", value: "Development" },
                            { title: "Graphics", value: "Graphics" },
                            { title: "Office", value: "Office" },
                            { title: "Games", value: "Game" },
                            { title: "Favourites", value: "Favorites" },
                            { title: "Recently used", value: "Recently Used" }
                        ]
                        delegate: Button {
                            required property var modelData
                            Layout.fillWidth: true
                            text: modelData.title
                            highlighted: root.category === modelData.value
                            onClicked: root.category = modelData.value
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            Frame {
                Layout.fillWidth: true
                Layout.fillHeight: true
                background: Rectangle { color: "#29384a"; border.color: MineTheme.borderSubtle; radius: 5 }
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8
                    TextField {
                        id: searchField
                        Layout.fillWidth: true
                        placeholderText: "Search applications, tools and keywords..."
                        onTextChanged: root.applyFilters()
                        onAccepted: root.launchSelected()
                    }
                    GridView {
                        id: appGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        cellWidth: 116
                        cellHeight: 104
                        model: filteredApplications
                        keyNavigationEnabled: true
                        highlightFollowsCurrentItem: true
                        focus: true
                        onCurrentIndexChanged: root.syncCurrentSelection()
                        onCurrentItemChanged: root.syncCurrentSelection()
                        Keys.onReturnPressed: root.launchSelected()
                        delegate: Button {
                            required property int index
                            required property string desktopId
                            required property string displayName
                            required property string iconName
                            required property string genericName
                            required property string comment
                            width: appGrid.cellWidth - 6
                            height: appGrid.cellHeight - 6
                            text: displayName
                            icon.name: iconName.startsWith("/") ? "" : iconName
                            icon.source: iconName.startsWith("/") ? "file://" + iconName : ""
                            icon.width: 42
                            icon.height: 42
                            display: AbstractButton.TextUnderIcon
                            highlighted: root.selectedDesktopId === desktopId
                            onClicked: {
                                appGrid.currentIndex = index
                                root.selectApplication(desktopId, displayName, iconName, genericName, comment)
                            }
                            Accessible.name: displayName
                            Accessible.description: genericName
                        }
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: appGrid.count === 0
                        text: "No applications found in this collection."
                        color: MineTheme.textSecondary
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            Frame {
                Layout.preferredWidth: 218
                Layout.fillHeight: true
                background: Rectangle { color: "#1d2a24"; border.color: MineTheme.borderSubtle; radius: 5 }
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 9
                    Label { text: "SELECTED ITEM"; color: MineTheme.success; font.pixelSize: 10; font.bold: true }
                    Item {
                        Layout.fillWidth: true
                        height: 94
                        ToolButton {
                            anchors.centerIn: parent
                            icon.name: root.selectedIcon.startsWith("/") ? "" : root.selectedIcon
                            icon.source: root.selectedIcon.startsWith("/") ? "file://" + root.selectedIcon : ""
                            icon.width: 68
                            icon.height: 68
                            enabled: root.selectedDesktopId.length > 0
                            Accessible.name: root.selectedName
                        }
                    }
                    Label {
                        Layout.fillWidth: true
                        text: root.selectedName.length ? root.selectedName : "Select an application"
                        color: MineTheme.textPrimary
                        font.pixelSize: 17
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }
                    Label {
                        Layout.fillWidth: true
                        text: root.selectedGenericName.length ? root.selectedGenericName : root.selectedComment
                        color: MineTheme.textSecondary
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                    }
                    Label {
                        Layout.fillWidth: true
                        text: root.selectedDesktopId
                        color: MineTheme.textMuted
                        wrapMode: Text.WrapAnywhere
                        font.pixelSize: 9
                    }
                    Button {
                        Layout.fillWidth: true
                        enabled: root.selectedDesktopId.length > 0
                        text: inventorySettings.favoriteIds.indexOf(root.selectedDesktopId) >= 0 ? "★ Remove favourite" : "☆ Add favourite"
                        onClicked: root.toggleFavorite()
                    }
                    Button {
                        Layout.fillWidth: true
                        enabled: root.selectedDesktopId.length > 0
                        text: root.pinnedDesktopIds.indexOf(root.selectedDesktopId) >= 0
                              ? "▣  UNPIN FROM HOTBAR" : "▣  PIN TO HOTBAR"
                        onClicked: root.togglePinned()
                    }
                    Item { Layout.fillHeight: true }
                    Button {
                        Layout.fillWidth: true
                        enabled: root.selectedDesktopId.length > 0
                        highlighted: true
                        text: "▶  LAUNCH"
                        onClicked: root.launchSelected()
                    }
                }
            }
        }
    }

    Keys.onEscapePressed: root.closeRequested()
    Keys.onReturnPressed: root.launchSelected()
}
