#!/usr/bin/env bash
# Trae las novedades de end-4 a la rama mi-escritorio y las copia a ~/.config.
# Uso: mi-escritorio estado | traer | aplicar
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
RAMA=mi-escritorio
ORIGEN="${MI_ESCRITORIO_ORIGEN:-dots/.config}"
DESTINO="${MI_ESCRITORIO_DESTINO:-$HOME/.config}"
RUTAS=(quickshell/ii hypr/hyprland hypr/hypridle.conf kde-material-you-colors/config.conf)
# Los genera el escritorio o tienen ajustes locales: nunca se pisan
EXCLUIR=(--exclude=/hypr/hyprland/colors.lua --exclude=/quickshell/ii/translations/en_US.json
         --exclude=/quickshell/ii/scripts/colors/random/random_danbooru_wall.sh)

copiar() { (cd "$ORIGEN" && rsync -rlpcR "${EXCLUIR[@]}" "$@" "${RUTAS[@]}" "$DESTINO/"); }
en_rama() { [ "$(git branch --show-current)" = "$RAMA" ] || { echo "Cambia antes a la rama: git switch $RAMA"; exit 1; }; }
pendientes() { copiar -n --out-format='  %n' | grep -v '/$' || true; }

case "${1:-estado}" in
estado)
  git fetch -q --no-tags upstream main
  echo "Novedades de end-4 sin traer: $(git rev-list --count HEAD..upstream/main)"
  git log --format='  %h %s' HEAD..upstream/main | head -20
  echo "Archivos que cambiaría «aplicar»:"; pendientes ;;
traer)
  en_rama
  [ -z "$(git status --porcelain)" ] || { echo "Hay cambios sin guardar en Git; haz commit antes."; exit 1; }
  git fetch -q --no-tags upstream main
  antes=$(git rev-parse HEAD)
  if ! git merge --no-edit upstream/main; then
    echo "Chocan con tus cambios:"; git diff --name-only --diff-filter=U
    git merge --abort; echo "No se cambió nada."; exit 1
  fi
  git diff --quiet "$antes" HEAD -- sdata/dist-arch || echo "Aviso: cambiaron las dependencias (sdata/dist-arch); revísalas antes de aplicar."
  echo "Ahora: mi-escritorio aplicar" ;;
aplicar)
  en_rama
  lista=$(pendientes); [ -n "$lista" ] || { echo "Todo está aplicado."; exit 0; }
  printf 'Se van a reemplazar o añadir:\n%s\n' "$lista"
  read -rp "¿Aplicar? [s/N] " r; [[ "$r" == [sS] ]] || { echo "Cancelado."; exit 0; }
  copia="$HOME/Respaldos/mi-escritorio-$(date +%F-%H%M%S)"; mkdir -p "$copia"
  copiar --backup --backup-dir="$copia"
  echo "Hecho. Lo reemplazado está en $copia" ;;
*) echo "Uso: mi-escritorio estado | traer | aplicar"; exit 1 ;;
esac
