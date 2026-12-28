function wt --description 'Crea un worktree de git aislado para un subagente: wt <rama> [base]'
    set -l rama $argv[1]
    test -n "$rama"; or begin; echo "uso: wt <rama> [base]"; return 1; end
    set -l raiz (git rev-parse --show-toplevel 2>/dev/null); or begin; echo "wt: no estás en un repositorio"; return 1; end
    set -l destino (dirname $raiz)/(basename $raiz)-wt/(string replace -a / - $rama)
    set -l base (test (count $argv) -gt 1; and echo $argv[2]; or echo HEAD)
    if git show-ref --verify --quiet refs/heads/$rama
        git worktree add $destino $rama
    else
        git worktree add -b $rama $destino $base
    end
    and cd $destino
end
