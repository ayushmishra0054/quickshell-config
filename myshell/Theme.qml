pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // colors, falling back to these if the file is missing
    readonly property color background: palette.background
    readonly property color surface:    palette.surface
    readonly property color foreground: palette.foreground
    readonly property color muted:      palette.muted
    readonly property color accent:     palette.accent
    readonly property color warning:    palette.warning
    readonly property color error:      palette.error
    readonly property color barBackground: Qt.rgba(background.r, background.g, background.b, 0.6)
    readonly property color surfaceGlass: Qt.rgba(surface.r, surface.g, surface.b, 0.3)
    readonly property color panelBackground: Qt.rgba(surface.r, surface.g, surface.b, 0.93)

    // fonts and layout stay hard-coded for now
    readonly property string iconFont: "FiraCode Nerd Font"
    readonly property string fontFamily: "Noto Sans Mono"
    readonly property int fontSize: 14
    readonly property int fontSizeSmall: 12
    readonly property int barHeight: 32
    readonly property int spacing: 8
    readonly property int padding: 10
    readonly property int radius: 6

    FileView {
        path: Quickshell.env("HOME") + "/.cache/myshell/palette.json"
        watchChanges: true
        onFileChanged: reload()

        adapter: JsonAdapter {
            id: palette
            property color background: "#1e1e2e"
            property color surface:    "#313244"
            property color foreground: "#cdd6f4"
            property color muted:      "#7f849c"
            property color accent:     "#89b4fa"
            property color warning:    "#f9e2af"
            property color error:      "#f38ba8"
        }
    }
}