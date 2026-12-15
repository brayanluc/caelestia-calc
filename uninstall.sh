#!/bin/sh
set -eu

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA_HOME/caelestia-calc"
BIN_FILE="$HOME/.local/bin/caelestia-calc"
ICON_FILE="$DATA_HOME/icons/hicolor/scalable/apps/caelestia-calc.svg"
DESKTOP_DIR="$DATA_HOME/applications"
DESKTOP_FILE="$DESKTOP_DIR/caelestia-calc.desktop"
PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/caelestia-calc.pid"

if [ -f "$PID_FILE" ]; then
    OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
    if [ -n "$OLD_PID" ] && kill -0 "$OLD_PID" 2>/dev/null && grep -qa "caelestia-calc" "/proc/$OLD_PID/cmdline" 2>/dev/null; then
        kill "$OLD_PID" 2>/dev/null || true
    fi
    rm -f "$PID_FILE"
fi

rm -f "$BIN_FILE" "$ICON_FILE" "$DESKTOP_FILE"
rm -rf "$APP_DIR"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
fi

echo "Caelestia Calc removed."
echo "Note: history and config kept in ${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/ (calc-history.json, calc-config.json)."
