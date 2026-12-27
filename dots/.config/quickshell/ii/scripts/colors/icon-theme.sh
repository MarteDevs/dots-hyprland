#!/usr/bin/env bash
# Icon pack for the dock and KDE apps. Usage: icon-theme.sh list | set PACK
# kde-material-you-colors applies the light or dark variant again on every wallpaper change.
set -euo pipefail
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/kde-material-you-colors/config.conf"
# name|light variant|dark variant
PACKS=("Breeze|breeze-plus|breeze-plus-dark" "Papirus|Papirus-Light|Papirus-Dark" "WhiteSur|WhiteSur-light|WhiteSur-dark" "Mac + Hatter|MacHatter-light|MacHatter-dark")

installed() { [ -e "/usr/share/icons/$1/index.theme" ] || [ -e "${XDG_DATA_HOME:-$HOME/.local/share}/icons/$1/index.theme" ]; }

case "${1:-}" in
list) # One line per installed pack, the current one starts with *
    current=$(sed -n 's/^iconsdark = //p' "$CONF")
    for pack in "${PACKS[@]}"; do
        IFS='|' read -r name light dark <<<"$pack"
        installed "$light" && installed "$dark" || continue
        [ "$dark" = "$current" ] && echo "*$name" || echo "$name"
    done ;;
set)
    for pack in "${PACKS[@]}"; do
        IFS='|' read -r name light dark <<<"$pack"
        [ "$name" = "${2:-}" ] || continue
        installed "$light" && installed "$dark" || { echo "$name is not installed" >&2; exit 1; }
        sed -i "s/^iconslight = .*/iconslight = $light/; s/^iconsdark = .*/iconsdark = $dark/" "$CONF"
        [ "$(gsettings get org.gnome.desktop.interface color-scheme)" = "'prefer-light'" ] && theme=$light || theme=$dark
        /usr/lib/plasma-changeicons "$theme"
        gsettings set org.gnome.desktop.interface icon-theme "$theme" # GTK apps
        qs -c ii ipc call shell reload # Icons are cached until the shell reloads
        exit
    done
    echo "Unknown pack: ${2:-}" >&2; exit 1 ;;
*) echo "Usage: $0 list | set PACK" >&2; exit 1 ;;
esac
