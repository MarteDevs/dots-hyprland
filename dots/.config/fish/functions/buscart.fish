function buscart --description 'Busca texto DENTRO de los archivos de una carpeta: buscart <texto> [carpeta]'
    test (count $argv) -ge 1; or begin; echo "uso: buscart <texto> [carpeta]"; return 1; end
    set -l carpeta (test (count $argv) -ge 2; and echo $argv[2]; or pwd)
    set -l sel (rg --line-number --no-heading --smart-case --color=always -- $argv[1] $carpeta 2>/dev/null |
        fzf --ansi --delimiter : --height=70% \
            --header 'Enter: abrir el archivo' \
            --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
            --preview-window='right:55%:+{2}-5')
    test -n "$sel"; or return
    xdg-open (string split -m1 : -- $sel)[1] >/dev/null 2>&1 &
    disown
end
