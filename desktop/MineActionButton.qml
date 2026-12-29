import QtQuick
import QtQuick.Controls

Button {
    id: root

    required property QtObject theme
    property bool destructive: false
    property bool quiet: false

    implicitHeight: Math.max(theme.controlHeight, theme.hitTarget)
    implicitWidth: Math.max(96, contentItem.implicitWidth + 32)
    padding: 16
    hoverEnabled: true

    contentItem: Text {
        text: root.text
        color: {
            if (!root.enabled) return theme.textMuted
            if (root.destructive || root.quiet) return theme.textPrimary
            return theme.accentText
        }
        font.pixelSize: theme.textBody
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: theme.radiusMedium
        color: {
            if (!root.enabled) return theme.surfaceOverlay
            if (root.destructive) return root.down ? "#A9433D" : "#853B37"
            if (root.quiet) return root.down ? theme.surfaceOverlay : "transparent"
            if (root.down) return theme.accentPressed
            if (root.hovered) return theme.accentHover
            return theme.accent
        }
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? theme.focus : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
    }
}