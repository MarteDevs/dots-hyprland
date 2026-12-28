function wtx --description 'Elimina un worktree (git se niega si tiene cambios sin guardar): wtx <rama>'
    set -l rama $argv[1]
    test -n "$rama"; or begin; echo "uso: wtx <rama>"; return 1; end
    set -l raiz (git rev-parse --show-toplevel 2>/dev/null); or return 1
    set -l destino (dirname $raiz)/(basename $raiz)-wt/(string replace -a / - $rama)
    git worktree remove $destino; and echo "worktree eliminado; la rama $rama se conserva"
end
