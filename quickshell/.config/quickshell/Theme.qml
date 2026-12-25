pragma Singleton

import Quickshell
import QtQuick

Singleton {
    // Paleta de colores (estilo Catppuccin Mocha)
    readonly property color background: "#e61e1e2e"
    readonly property color surface: "#313244"
    readonly property color surfaceHover: "#45475a"
    readonly property color border: "#45475a"

    readonly property color text: "#cdd6f4"
    readonly property color textMuted: "#a6adc8"

    readonly property color accent: "#cba6f7"
    readonly property color accentText: "#11111b"
    readonly property color green: "#a6e3a1"
    readonly property color yellow: "#f9e2af"
    readonly property color red: "#f38ba8"

    // Tipografia y dimensiones
    readonly property string fontFamily: "MesloLGS Nerd Font"
    readonly property int fontSize: 13
    readonly property int barHeight: 34
    readonly property int radius: 8
    readonly property int spacing: 8
}
