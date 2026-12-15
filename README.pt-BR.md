# Caelestia Calc

<p align="left">
  <a href="README.md">English</a> | <strong>Português (BR)</strong>
</p>

<p align="left">
  <img src="https://img.shields.io/badge/Quickshell-QML-dfc2a8?style=flat-square&logo=qt&logoColor=161412" alt="Quickshell QML" />
  <img src="https://img.shields.io/badge/Engine-qalc%20(libqalculate)-5d644f?style=flat-square" alt="qalc libqalculate" />
  <img src="https://img.shields.io/badge/Wayland-Compositors-4b4238?style=flat-square&logo=wayland&logoColor=ebe4dc" alt="Wayland" />
  <img src="https://img.shields.io/badge/UI-Material%203%20Expressive-302c27?style=flat-square" alt="Material 3 Expressive" />
</p>

Calculadora científica flutuante pensada para o **Caelestia Shell**, construída com **Quickshell** e **libqalculate (`qalc`)**. Sincroniza automaticamente com as cores dinâmicas do seu tema (`scheme.json`), segue o estilo Material 3 Expressive, ajusta o idioma (`EN` / `PT-BR`) conforme o sistema e funciona tanto no Hyprland quanto em outros compositors Wayland.

<p align="center">
  <img src="screenshot.png" alt="Caelestia Calc — tela inicial" width="580" />
</p>

<p align="center">
  <img src="screenshot2.png" alt="Caelestia Calc — histórico e cálculos" width="580" />
</p>

## Recursos

- **Tema dinâmico:** lê o `scheme.json` do Caelestia em tempo real e adapta a opacidade automaticamente fora do Hyprland.
- **Motor `qalc` ao vivo:** prévia instantânea enquanto você digita, modos `DEG` / `RAD` e funções científicas (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `xʸ`, `x!`, `π`, `e`).
- **Histórico persistente:** lista segmentada no padrão M3E com limite configurável (`1` a `100` itens via slider), botão `ANS` e exclusão individual ou em lote.
- **Idioma automático:** alterna entre português do Brasil e inglês com base no locale do sistema.
- **Fluxo rápido no teclado:** atalhos para calcular (`Enter`), limpar (`Esc`), copiar com `wl-copy` (`Ctrl + C`) e fechar (`Ctrl + Q` / `Ctrl + W`).
- **Integração completa:** instala ícone SVG, atalho `.desktop` bilíngue no launcher e script de toggle por PID independente de compositor.

## Dependências

- `quickshell`
- `libqalculate` (`qalc`)
- `wl-clipboard` (`wl-copy`)

## Instalação

### Instalação Rápida (One-Liner — Qualquer Linux / Wayland)

Instala em `~/.local/` e remove o clone temporário automaticamente:

```sh
git clone --depth 1 [https://github.com/brayanluc/caelestia-calc.git](https://github.com/brayanluc/caelestia-calc.git) /tmp/caelestia-calc && /tmp/caelestia-calc/install.sh && rm -rf /tmp/caelestia-calc
```

### Arch / CachyOS — Pacote Pronto (GitHub Releases)

Baixe o arquivo `.pkg.tar.zst` na página de [Releases](https://github.com/brayanluc/caelestia-calc/releases/latest) e instale direto com o `pacman`:

```sh
sudo pacman -U caelestia-calc-1.0.0-1-any.pkg.tar.zst
```

### Arch / CachyOS — Compilar Localmente (`makepkg`)

```sh
git clone --depth 1 [https://github.com/brayanluc/caelestia-calc.git](https://github.com/brayanluc/caelestia-calc.git) /tmp/caelestia-calc
cd /tmp/caelestia-calc/aur
makepkg -si
rm -rf /tmp/caelestia-calc
```

> **Nota:** o `aur/PKGBUILD` já está pronto para publicação no AUR assim que o cadastro de novas contas reabrir.

## Desinstalação

Se instalou pelo script rápido:

```sh
git clone --depth 1 [https://github.com/brayanluc/caelestia-calc.git](https://github.com/brayanluc/caelestia-calc.git) /tmp/caelestia-calc && /tmp/caelestia-calc/uninstall.sh && rm -rf /tmp/caelestia-calc
```

Se instalou via `pacman` / `makepkg`:

```sh
sudo pacman -Rns caelestia-calc
```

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
