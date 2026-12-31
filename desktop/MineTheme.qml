pragma Singleton
import QtQuick

QtObject {
    readonly property color background: "#18202a"
    readonly property color surface: "#17232d"
    readonly property color surfaceRaised: "#f017232d"
    readonly property color surfaceOverlay: "#990c141b"
    readonly property color textPrimary: "#ffffff"
    readonly property color textSecondary: "#c1d0da"
    readonly property color textMuted: "#9eb5c6"
    readonly property color borderSubtle: "#446c8294"
    readonly property color borderStrong: "#668ba2b4"
    readonly property color success: "#a9d7a7"
    readonly property color warning: "#e5c98e"
    readonly property color danger: "#d98b70"

    readonly property int radiusSmall: 7
    readonly property int radiusMedium: 10
    readonly property int radiusLarge: 14
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 14
    readonly property int spacingLarge: 20
}
