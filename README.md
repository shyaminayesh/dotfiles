# dotfiles

Hyprland desktop on Arch Linux.

![desktop](docs/screenshot.jpg)

## What's in here

| Path | What |
|---|---|
| `.config/hypr/hyprland.lua` | Hyprland (Lua config): look, input, gestures, keybinds, window rules |
| `.config/hypr/hyprlock.conf` | Lock screen (fingerprint first, password fallback) |
| `.config/hypr/hypridle.conf` | Idle: dim 4.5m, lock 5m, screen off 6m, suspend 30m on battery |
| `.config/hypr/hyprpaper.conf` | Wallpaper |
| `.config/hypr/scripts/` | `screenshot.sh`, `volume.sh`, `lockinfo.sh` |
| `.config/waybar/` | Top bar (floating pills) |
| `.config/rofi/` | Launcher, full-screen app grid over a blurred desktop |
| `.config/mako/` | Notifications |
| `.config/avizo/` | Volume/brightness OSD |
| `.config/alacritty/` | Terminal |
| `.config/gtk-3.0/`, `.config/gtk-4.0/` | Dark GTK theme (adw-gtk3-dark) |
| `.config/act/actrc` | act (local GitHub Actions): runner label → image mappings |
| `PKGBUILD` | `shyamin-base` meta package with everything the configs use |

## Install

```sh
git clone git@github.com:shyaminayesh/dotfiles.git ~/.config/dotfiles

# dependencies (avizo is from the AUR, install it first)
yay -S --needed avizo
cd ~/.config/dotfiles && makepkg -si

# link the configs, e.g.
ln -s ~/.config/dotfiles/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua
```

Configs are linked file by file (or per directory for `rofi`, `avizo`, `hypr/scripts`).

## Keys

| Key | Action |
|---|---|
| `ALT + Return` | Terminal |
| `SUPER + R` | App launcher |
| `SUPER + L` | Lock |
| `ALT + 1..0` / `ALT + SHIFT + 1..0` | Switch / move to workspace |
| `ALT + F` | Fullscreen |
| `CTRL + Space` | Toggle floating |
| `PRINT` / `SHIFT + PRINT` / `ALT + PRINT` | Screenshot area / screen / window |
| 3-finger swipe | Switch workspace |
