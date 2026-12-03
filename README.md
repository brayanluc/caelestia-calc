# Caelestia Calc

![Demonstração do Caelestia Calc](https://github.com/brayanluc/caelestia-calc/raw/main/screenshot.png)

Calculadora flutuante para Hyprland + Caelestia Shell feita com Quickshell e `qalc` (`libqalculate`).

## Recursos

- Interface translúcida sincronizada com a paleta dinâmica do Caelestia (`scheme.json`)
- Cálculo em tempo real via `qalc` com modos `DEG` / `RAD` e funções científicas (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `xʸ`, `x!`, `π`, `e`)
- Trava contra operadores seguidos e confirmações incompletas
- Histórico persistente em `~/.local/state/caelestia/calc-history.json` com botão `ANS` e remoção individual/em lote
- Cópia rápida para o clipboard Wayland (`wl-copy`)

## Dependências

- `quickshell`
- `libqalculate` (`qalc`)
- `wl-clipboard` (`wl-copy`)
- `fish`

## Instalação

```fish
git clone [https://github.com/brayanluc/caelestia-calc.git](https://github.com/brayanluc/caelestia-calc.git) ~/.local/share/caelestia-calc
~/.local/share/caelestia-calc/install.fish
```
