#!/usr/bin/env bash
# Guarda el fondo actual en Wallpapers/dia o Wallpapers/noche: los aleatorios se sobrescriben entre sí. Uso: save-wallpaper.sh dia|noche
set -uo pipefail
[[ "${1:-}" == dia || "${1:-}" == noche ]] || { echo "Uso: $0 dia|noche" >&2; exit 1; }
notify() { notify-send -a "Fondo de pantalla" "$1" "$2"; }

img=$(jq -r '.background.wallpaperPath // empty' "${XDG_CONFIG_HOME:-$HOME/.config}/illogical-impulse/config.json")
img="${img#file://}"
if [[ ! -f "$img" || ! "${img,,}" =~ \.(jpe?g|png|webp)$ ]]; then
    notify "No se pudo guardar el fondo" "Solo se guardan imágenes, no vídeos"
    exit 1
fi

dir="$(xdg-user-dir PICTURES)/Wallpapers/$1"
mkdir -p "$dir"
# Puede estar ya guardado con otro nombre
while IFS= read -r -d '' other; do
    if cmp -s "$img" "$other"; then notify "Ya lo tenías guardado" "$1/$(basename "$other")"; exit 0; fi
done < <(find "$dir" -maxdepth 1 -type f -size "$(stat -Lc %s "$img")c" -print0)

out="$dir/fondo-$(date +%Y-%m-%d-%H%M%S).${img##*.}"
if cp --update=none-fail "$img" "$out"; then
    notify "Fondo guardado" "$1/$(basename "$out")"
else
    notify "No se pudo guardar el fondo" "Revisa el espacio y la carpeta $dir"
    exit 1
fi
