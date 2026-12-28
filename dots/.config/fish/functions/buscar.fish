function buscar --description 'Busca archivos y carpetas por nombre (tu home y los discos montados): buscar [texto]'
    set -l patron (test (count $argv) -gt 0; and string join ' ' -- $argv; or echo .)
    set -l raices ~
    test -d /run/media/marte; and set -a raices /run/media/marte
    set -l sel (fd --hidden --color=never \
            --exclude .git --exclude node_modules --exclude .cache --exclude .npm \
            --exclude .cargo --exclude .rustup --exclude .var --exclude .local/share/Steam \
            --exclude '$RECYCLE.BIN' --exclude 'System Volume Information' \
            -- $patron $raices 2>/dev/null |
        fzf --expect=alt-enter --height=70% --scroll-off=3 \
            --header 'Enter: abrir · Alt+Enter: mostrar su carpeta' \
            --preview 'if test -d {}; eza -la --icons=always --color=always {}; else; bat --color=always --style=numbers --line-range=:80 {} 2>/dev/null; end' \
            --preview-window=right:50%)
    test (count $sel) -ge 2; or return
    set -l ruta $sel[2]
    test "$sel[1]" = alt-enter; and set ruta (dirname $ruta)
    xdg-open $ruta >/dev/null 2>&1 &
    disown
end
