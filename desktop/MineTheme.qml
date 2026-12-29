import QtQuick

QtObject {
    id: theme

    // MineLinux visual language: deep slate surfaces, warm stone borders,
    // and restrained ore-green accents. Minecraft references stay in texture
    // and iconography; everyday controls remain clean and legible.
    readonly property color canvas: "#101820"
    readonly property color surface: "#18232D"
    readonly property color surfaceRaised: "#202E39"
    readonly property color surfaceOverlay: "#263642"
    readonly property color border: "#344754"
    readonly property color borderStrong: "#526775"

    readonly property color textPrimary: "#F3F6F7"
    readonly property color textSecondary: "#B7C5CD"
    readonly property color textMuted: "#8496A1"
    readonly property color accent: "#65C879"
    readonly property color accentText: "#101820"
    readonly property color accentHover: "#7DDB8E"
    readonly property color accentPressed: "#3E9E58"
    readonly property color accentSubtle: "#203F30"
    readonly property color focus: "#A8F0B5"

    readonly property color success: "#65C879"
    readonly property color warning: "#E7B65D"
    readonly property color danger: "#E47770"
    readonly property color info: "#78BCE8"

    readonly property int space2: 8
    readonly property int space3: 12
    readonly property int space4: 16
    readonly property int space5: 20
    readonly property int space6: 24
    readonly property int space8: 32
    readonly property int space10: 40

    readonly property int radiusSmall: 6
    readonly property int radiusMedium: 10
    readonly property int radiusLarge: 16
    readonly property int radiusWindow: 18

    readonly property int textCaption: 12
    readonly property int textBody: 14
    readonly property int textBodyLarge: 16
    readonly property int textHeading: 20
    readonly property int textTitle: 28

    readonly property int controlHeight: 44
    readonly property int controlHeightCompact: 32
    readonly property int hitTarget: 44
}