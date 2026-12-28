# Saludo con los datos del PC, solo si caben con el dibujo (así las divisiones pequeñas salen limpias)
function fish_greeting
    if test "$TERM" = xterm-kitty -a "$COLUMNS" -ge 84 -a "$LINES" -ge 24
        fastfetch
    end
end
