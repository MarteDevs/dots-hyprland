# Elige el diseño según el tamaño de la terminal: logo a la izquierda, arriba, o solo texto.
function fastfetch --description 'fastfetch con espadas si caben'
    set -l cols (tput cols 2>/dev/null; or echo 0)
    set -l filas (tput lines 2>/dev/null; or echo 0)
    set -l dir ~/.config/fastfetch
    if test $cols -ge 84 -a $filas -ge 24
        command fastfetch -c $dir/config-izquierda.jsonc $argv
    else if test $cols -ge 50 -a $filas -ge 36
        command fastfetch -c $dir/config-arriba.jsonc $argv
    else
        command fastfetch -c $dir/config-arriba.jsonc --logo none $argv
    end
end
