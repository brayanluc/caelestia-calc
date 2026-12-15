pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string mode: "dark"
    property color surface: "#141317"
    property color surfaceContainerLowest: "#0e0e12"
    property color surfaceContainerLow: "#1c1b1f"
    property color surfaceContainer: "#201f23"
    property color surfaceContainerHigh: "#2b2930"
    property color surfaceContainerHighest: "#36343b"
    property color fgSurface: "#e5e1e7"
    property color fgSurfaceVariant: "#c8c5d1"
    property color outlineVariant: "#47464f"
    property color primary: "#c2c1ff"
    property color fgPrimary: "#2a2a60"
    property color primaryContainer: "#7171ac"
    property color fgPrimaryContainer: "#ffffff"
    property color secondaryContainer: "#46465f"
    property color fgSecondaryContainer: "#e2e0f9"
    property color tertiary: "#efb8c8"
    property color tertiaryContainer: "#bb7da9"
    property color fgTertiaryContainer: "#000000"
    property color error: "#ffb4ab"

    readonly property string stateDir: {
        const xdg = Quickshell.env("XDG_STATE_HOME")
        return (xdg && xdg.length > 0 ? xdg : Quickshell.env("HOME") + "/.local/state") + "/caelestia"
    }

    readonly property bool isHyprland: {
        const sig = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
        return sig !== undefined && sig !== null && sig.length > 0
    }

    function pickFont(candidates, fallback) {
        const avail = Qt.fontFamilies()
        for (let i = 0; i < candidates.length; i++) {
            if (avail.indexOf(candidates[i]) !== -1) return candidates[i]
        }
        return fallback
    }

    readonly property string fontMono: pickFont(
        ["JetBrainsMono Nerd Font", "JetBrains Mono", "CaskaydiaCove Nerd Font", "FiraCode Nerd Font", "Noto Sans Mono"],
        "monospace"
    )
    readonly property string fontSans: pickFont(
        ["Google Sans Flex", "Rubik", "Inter", "Noto Sans"],
        "sans-serif"
    )
    readonly property bool hasNerdFont: /Nerd Font/i.test(fontMono)

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a)
    }

    function parseScheme(raw) {
        try {
            const data = JSON.parse(raw)
            if (data.mode) root.mode = data.mode
            const c = data.colours || {}
            const map = {
                surface: "surface",
                surfaceContainerLowest: "surfaceContainerLowest",
                surfaceContainerLow: "surfaceContainerLow",
                surfaceContainer: "surfaceContainer",
                surfaceContainerHigh: "surfaceContainerHigh",
                surfaceContainerHighest: "surfaceContainerHighest",
                onSurface: "fgSurface",
                onSurfaceVariant: "fgSurfaceVariant",
                outlineVariant: "outlineVariant",
                primary: "primary",
                onPrimary: "fgPrimary",
                primaryContainer: "primaryContainer",
                onPrimaryContainer: "fgPrimaryContainer",
                secondaryContainer: "secondaryContainer",
                onSecondaryContainer: "fgSecondaryContainer",
                tertiary: "tertiary",
                tertiaryContainer: "tertiaryContainer",
                onTertiaryContainer: "fgTertiaryContainer",
                error: "error"
            }
            for (const k in map) {
                if (c[k]) root[map[k]] = "#" + c[k].replace(/^#/, "")
            }
        } catch (e) {}
    }

    FileView {
        path: root.stateDir + "/scheme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.parseScheme(text())
    }
}
