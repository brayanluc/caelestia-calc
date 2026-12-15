#!/bin/sh
set -eu

REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA_HOME/caelestia-calc"
BIN_DIR="$HOME/.local/bin"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"
ICON_DIR="$DATA_HOME/icons/hicolor/scalable/apps"
DESKTOP_DIR="$DATA_HOME/applications"

missing=""
command -v qs >/dev/null 2>&1 || command -v quickshell >/dev/null 2>&1 || missing="$missing quickshell"
command -v qalc >/dev/null 2>&1 || missing="$missing libqalculate(qalc)"
command -v wl-copy >/dev/null 2>&1 || missing="$missing wl-clipboard"

if [ -n "$missing" ]; then
    echo "Aviso: dependências não encontradas no PATH:$missing" >&2
fi

mkdir -p "$APP_DIR" "$BIN_DIR" "$STATE_DIR" "$ICON_DIR" "$DESKTOP_DIR"

APP_REAL="$(CDPATH= cd -- "$APP_DIR" && pwd -P)"
if [ "$REPO_DIR" != "$APP_REAL" ]; then
    cp -f "$REPO_DIR"/*.qml "$REPO_DIR/qmldir" "$APP_DIR/"
fi

install -Dm755 "$REPO_DIR/bin/caelestia-calc" "$BIN_DIR/caelestia-calc"
install -Dm644 "$REPO_DIR/assets/caelestia-calc.svg" "$ICON_DIR/caelestia-calc.svg"

sed \
    -e "s|@EXEC@|$BIN_DIR/caelestia-calc|g" \
    -e "s|@ICON@|$ICON_DIR/caelestia-calc.svg|g" \
    "$REPO_DIR/assets/caelestia-calc.desktop" > "$DESKTOP_DIR/caelestia-calc.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
fi

echo "Caelestia Calc instalado com sucesso:"
echo "  App:     $APP_DIR"
echo "  Binário: $BIN_DIR/caelestia-calc"
echo "  Ícone:   $ICON_DIR/caelestia-calc.svg"
echo "  Atalho:  $DESKTOP_DIR/caelestia-calc.desktop"
echo ""
echo "Opcional (Hyprland + Caelestia) — adicione ao ~/.config/caelestia/hypr-user.lua:"
echo 'hl.bind("SUPER + C", hl.dsp.exec_cmd(home .. "/.local/bin/caelestia-calc"))'
echo 'hl.window_rule({'
echo '    name = "caelestia-calc-float",'
echo '    match = { title = "^(Caelestia Calc)$" },'
echo '    float = true,'
echo '    center = true,'
echo '})'
