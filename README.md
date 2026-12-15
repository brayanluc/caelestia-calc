# Caelestia Calc

<p align="center">
  <img src="screenshot.png" alt="Caelestia Calc — tela principal" width="48%" />
  <img src="screenshot2.png" alt="Caelestia Calc — histórico e tema" width="48%" />
</p>

Calculadora flutuante para Caelestia Shell feita com Quickshell e `qalc` (`libqalculate`), com suporte a Hyprland e outros compositors Wayland.

## Recursos

- Interface Material 3 Expressive (M3E) sincronizada com a paleta dinâmica do Caelestia (`scheme.json`)
- Cálculo em tempo real via `qalc` com modos `DEG` / `RAD` e funções científicas (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `xʸ`, `x!`, `π`, `e`)
- Histórico persistente em lista segmentada M3E com limite configurável (`1` a `100` itens), botão `ANS` e remoção individual ou em lote
- Cópia rápida para o clipboard Wayland (`wl-copy`)
- Atalho integrado no launcher (`.desktop` + ícone SVG) e toggle por PID independente de compositor

## Dependências

- `quickshell`
- `libqalculate` (`qalc`)
- `wl-clipboard` (`wl-copy`)

## Instalação

```sh
git clone https://github.com/brayanluc/caelestia-calc.git ~/.local/share/caelestia-calc
~/.local/share/caelestia-calc/install.sh
```

O script instala o binário em `~/.local/bin/caelestia-calc`, o ícone SVG em `~/.local/share/icons/hicolor/scalable/apps/` e o atalho no launcher em `~/.local/share/applications/caelestia-calc.desktop`.

## Atalho global e centralização (Hyprland + Caelestia)

Opcionalmente, adicione ao `~/.config/caelestia/hypr-user.lua`:

```lua
hl.bind("SUPER + C", hl.dsp.exec_cmd(home .. "/.local/bin/caelestia-calc"))

hl.window_rule({
    name   = "caelestia-calc-float",
    match  = { title = "^(Caelestia Calc)$" },
    float  = true,
    center = true,
})
```
