function dev --description 'Abre un espacio de trabajo (código | agente | pruebas) en el directorio dado'
    set -l dir (test (count $argv) -gt 0; and echo $argv[1]; or pwd)
    test -d "$dir"; or begin; echo "dev: no existe $dir"; return 1; end
    kitty --detach --directory (realpath $dir) --session ~/.config/kitty/sesiones/trabajo.session
end
