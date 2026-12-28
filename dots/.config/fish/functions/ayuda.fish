function ayuda --description 'Guía de comandos de la terminal: ayuda [tema]'
    set -l f ~/.config/ayuda-terminal/comandos.txt
    awk -v filtro="$argv[1]" '
        BEGIN { ancho = 30; mostrar = 1 }
        /^# / {
            t = substr($0, 3)
            mostrar = (filtro == "" || index(tolower(t), tolower(filtro)) > 0)
            if (mostrar) printf "\n\033[1;32m%s\033[0m\n", t
            next
        }
        /^[^#].* \| / && mostrar {
            i = index($0, " | ")
            printf "  \033[36m%-" ancho "s\033[0m %s\n", substr($0, 1, i - 1), substr($0, i + 3)
        }
    ' $f
    echo
end
