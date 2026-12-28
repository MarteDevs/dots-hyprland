#!/usr/bin/env bash
# Trae las novedades de end-4 a la rama mi-escritorio y las copia a ~/.config.
# Uso: mi-escritorio estado | traer | aplicar
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
RAMA=mi-escritorio
ORIGEN="${MI_ESCRITORIO_ORIGEN:-dots/.config}"
DESTINO="${MI_ESCRITORIO_DESTINO:-$HOME/.config}"
RUTAS=(quickshell/ii hypr/hyprland hypr/hypridle.conf hypr/custom matugen/config.toml matugen/templates/hyprland matugen/templates/pear
       kitty/kitty.conf kitty/agentes.conf kitty/sesiones starship.toml btop/btop.conf yazi/theme.toml fastfetch
       fish/config.fish fish/conf.d/agentes.fish fish/functions ayuda-terminal/comandos.txt)
# Los genera el escritorio o tienen ajustes locales: nunca se pisan
EXCLUIR=(--exclude=/hypr/hyprland/colors.lua --exclude=/quickshell/ii/translations/en_US.json
         --exclude=/quickshell/ii/scripts/colors/random/random_danbooru_wall.sh)

copiar() { (cd "$ORIGEN" && rsync -rlpcR "${EXCLUIR[@]}" "$@" "${RUTAS[@]}" "$DESTINO/"); }
en_rama() { [ "$(git branch --show-current)" = "$RAMA" ] || { echo "Cambia antes a la rama: git switch $RAMA"; exit 1; }; }
pendientes() { copiar -n --out-format='  %n' | grep -v '/$' || true; }

# Lee un entorno por la entrada y avisa de listas con carpetas repetidas: hacen lento abrir las apps
repetidas() { tr '\0' '\n' | awk -F= '{ n = split(substr($0, length($1) + 2), d, ":"); u = 0; split("", v); for (i = 1; i <= n; i++) if (!v[d[i]]++) u++
  if (n > 20 && n > 3 * u) { print "  AVISO: " $1 " tiene " n " carpetas y solo " u " distintas"; mal = 1 } } END { if (!mal) print "  bien" }'; }

case "${1:-estado}" in
estado)
  git fetch -q --no-tags upstream main
  echo "Novedades de end-4 sin traer: $(git rev-list --count HEAD..upstream/main)"
  git log --format='  %h %s' HEAD..upstream/main | head -20
  echo "Archivos que cambiaría «aplicar»:"; pendientes
  dock=$(pgrep -xof 'qs -c ii') && { echo "Listas de carpetas del dock:"; repetidas < "/proc/$dock/environ"; } || true ;;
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
  # Hyprland pierde de vista los archivos reemplazados y seguiría con la versión anterior
  [ "$DESTINO" != "$HOME/.config" ] || hyprctl reload config-only >/dev/null || true
  echo "Hecho. Lo reemplazado está en $copia" ;;
*) echo "Uso: mi-escritorio estado | traer | aplicar"; exit 1 ;;
esac
