#!/usr/bin/env bash
# Fondo aleatorio de Danbooru, solo contenido general (rating:g): horizontal, de al menos 1920 px de ancho.
#   random_danbooru_wall.sh            descarga una imagen a ~/Pictures/Wallpapers y la pone de fondo
#   random_danbooru_wall.sh --probar   elige y descarga a una carpeta temporal, SIN cambiar el fondo
# User-Agent propio: Danbooru (Cloudflare) devuelve 403 al user agent de navegador de networking.userAgent.
UA="illogical-impulse-wallpaper/1.0"
API="https://danbooru.donmai.us/posts/random.json"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PICTURES_DIR=$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")
config="$HOME/.config/illogical-impulse/config.json"
probar=0; [ "${1:-}" = "--probar" ] && probar=1

# El servidor ya filtra por rating y proporción; el resto (vídeos, tamaño, borrados) se filtra aquí.
FILTRO='select(.rating=="g" and (.file_ext|test("^(jpg|jpeg|png|webp)$")) and .image_width>=1920
        and (.image_width/.image_height)<=2.4 and .file_size<=20000000
        and .is_banned!=true and .is_deleted!=true) | [.id, .file_ext, .file_url] | @tsv'

for _ in $(seq 1 12); do
    post=$(curl -fsS -m 20 -A "$UA" -G "$API" --data-urlencode "tags=rating:g ratio:>=1.6") || { sleep 1; continue; }
    IFS=$'\t' read -r id ext link < <(jq -r "$FILTRO" <<<"$post" 2>/dev/null)
    [ -n "${link:-}" ] && break
    sleep 0.3
done
[ -n "${link:-}" ] || { echo "No encontré una imagen adecuada en Danbooru. Inténtalo otra vez."; exit 1; }

if [ "$probar" = 1 ]; then dir=$(mktemp -d); else dir="$PICTURES_DIR/Wallpapers"; mkdir -p "$dir"; fi
tmp="$dir/.danbooru_$id.$ext.part"
curl -fsS -m 120 -A "$UA" "$link" -o "$tmp" || { rm -f "$tmp"; echo "Falló la descarga de $link"; exit 1; }
file --mime-type -b "$tmp" | grep -q '^image/' || { rm -f "$tmp"; echo "Lo descargado no es una imagen"; exit 1; }

if [ "$probar" = 1 ]; then
    echo "Prueba OK: post $id ($ext), $(du -h "$tmp" | cut -f1), $(file -b "$tmp" | cut -c1-70)"
    echo "Página: https://danbooru.donmai.us/posts/$id"
    rm -rf "$dir"; exit 0
fi

# Mismo criterio que el de Konachan: no pisar el fondo actual
downloadPath="$dir/random_wallpaper.$ext"
current=$(jq -r '.background.wallpaperPath // empty' "$config" 2>/dev/null)
[ "$downloadPath" = "$current" ] && downloadPath="$dir/random_wallpaper-1.$ext"
mv -f "$tmp" "$downloadPath"
echo "Danbooru post $id → $downloadPath"
"$SCRIPT_DIR/../switchwall.sh" --image "$downloadPath"
