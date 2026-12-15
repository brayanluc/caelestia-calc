# Caelestia Calc

<p align="left">
  <strong>English</strong> | <a href="README.pt-BR.md">Português (BR)</a>
</p>

<p align="left">
  <img src="https://img.shields.io/badge/Quickshell-QML-dfc2a8?style=flat-square&logo=qt&logoColor=161412" alt="Quickshell QML" />
  <img src="https://img.shields.io/badge/Engine-qalc%20(libqalculate)-5d644f?style=flat-square" alt="qalc libqalculate" />
  <img src="https://img.shields.io/badge/Wayland-Compositors-4b4238?style=flat-square&logo=wayland&logoColor=ebe4dc" alt="Wayland" />
  <img src="https://img.shields.io/badge/UI-Material%203%20Expressive-302c27?style=flat-square" alt="Material 3 Expressive" />
</p>

Floating scientific calculator designed for **Caelestia Shell**, built with **Quickshell** and **libqalculate (`qalc`)**. Automatically syncs with your dynamic Caelestia color scheme (`scheme.json`), follows Material 3 Expressive principles, adapts its language (`EN` / `PT-BR`) to your system locale, and works on Hyprland as well as other Wayland compositors.

<p align="center">
  <img src="screenshot.png" alt="Caelestia Calc — main view" width="580" />
</p>

<p align="center">
  <img src="screenshot2.png" alt="Caelestia Calc — history and calculations" width="580" />
</p>

## Features

- **Dynamic theming:** watches Caelestia's `scheme.json` in real time and automatically adapts background opacity outside Hyprland.
- **Live `qalc` engine:** instant preview as you type, `DEG` / `RAD` toggle, and scientific functions (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `xʸ`, `x!`, `π`, `e`).
- **Persistent history:** M3E segmented list with a configurable limit (`1`–`100` items via slider), `ANS` button, and single or bulk deletion.
- **Automatic language detection:** switches between English and Brazilian Portuguese based on system locale.
- **Keyboard-first workflow:** calculate (`Enter`), clear (`Esc`), copy with `wl-copy` (`Ctrl + C`), and close (`Ctrl + Q` / `Ctrl + W`).
- **Full desktop integration:** installs an SVG icon, bilingual `.desktop` launcher entry, and a compositor-agnostic PID toggle script.

## Dependencies

- `quickshell`
- `libqalculate` (`qalc`)
- `wl-clipboard` (`wl-copy`)

## Installation

```sh
git clone [https://github.com/brayanluc/caelestia-calc.git](https://github.com/brayanluc/caelestia-calc.git) ~/.local/share/caelestia-calc
~/.local/share/caelestia-calc/install.sh
```

The installer sets up:
- **App:** `~/.local/share/caelestia-calc`
- **Binary:** `~/.local/bin/caelestia-calc`
- **SVG Icon:** `~/.local/share/icons/hicolor/scalable/apps/caelestia-calc.svg`
- **Launcher Entry:** `~/.local/share/applications/caelestia-calc.desktop`

## Global Shortcut & Centering (Hyprland + Caelestia)

Optionally add to `~/.config/caelestia/hypr-user.lua`:

```lua
hl.bind("SUPER + C", hl.dsp.exec_cmd(home .. "/.local/bin/caelestia-calc"))

hl.window_rule({
    name   = "caelestia-calc-float",
    match  = { title = "^(Caelestia Calc)$" },
    float  = true,
    center = true,
})
```
