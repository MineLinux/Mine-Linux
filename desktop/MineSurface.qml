import QtQuick

Rectangle {
    id: root

    required property QtObject theme
    property bool elevated: false
    property bool interactive: false

    radius: theme.radiusLarge
    color: elevated ? theme.surfaceRaised : theme.surface
    border.width: interactive ? 1 : 0
    border.color: interactive ? theme.borderStrong : "transparent"
    antialiasing: true
}