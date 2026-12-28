# Entorno de trabajo con subagentes. Cada herramienta se activa solo si existe.
status is-interactive; or return

# Herramientas opcionales
type -q zoxide;  and zoxide init fish --cmd cd | source
type -q fzf;     and fzf --fish | source
# atuin va después de fzf para que Ctrl+R abra su buscador
type -q atuin;   and atuin init fish --disable-up-arrow | source
type -q direnv;  and direnv hook fish | source
set -gx EDITOR (type -q nvim; and echo nvim; or echo nano)
set -gx PAGER less
set -gx LESS -RFX
type -q bat; and set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border --info=inline"
type -q fd; and set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --exclude .git"

# Git
abbr -a g git
abbr -a gs 'git status -sb'
abbr -a gd 'git diff'
abbr -a gds 'git diff --staged'
abbr -a gl 'git log --oneline --graph --decorate -n 20'
abbr -a gp 'git pull --rebase'
abbr -a lg lazygit

# Ver y buscar
abbr -a ll 'eza -l --icons=auto --git'
abbr -a la 'eza -la --icons=auto --git'
abbr -a lt 'eza --tree --level=2 --icons=auto'
type -q bat; and abbr -a cat 'bat --paging=never'
abbr -a rg 'rg --smart-case'

# Agentes
abbr -a cc claude
abbr -a ccc 'claude --continue'
abbr -a ccr 'claude --resume'
