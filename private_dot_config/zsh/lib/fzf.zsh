# Native cached fzf integration (replaces zimfw/fzf; 0 startup forks).
# Runs after compinit and before fzf-tab and zsh-vi-mode inside zsh-defer.

(( ${+commands[fzf]} )) || return 0

_zsh_source_cached fzf "${commands[fzf]}" fzf --zsh || return

export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --bind=ctrl-k:kill-line --color=$_dracula_fzf_colors"
unset _dracula_fzf_colors

export FZF_CTRL_R_OPTS='--tmux 80%,60%'
export FZF_COMPLETION_OPTS='--tmux 80%,60%'

if (( ${+commands[fd]} )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  _fzf_compgen_path() { command fd --hidden --follow --exclude .git . "$1"; }
  _fzf_compgen_dir()  { command fd --type d --hidden --follow --exclude .git . "$1"; }
fi

if (( ${+commands[eza]} )); then
  export FZF_ALT_C_OPTS="--tmux 80%,60% --bind ctrl-/:toggle-preview --preview 'eza --tree --level=2 --icons=auto --color=always -- {}'"
  export FZF_CTRL_T_OPTS="--tmux 80%,60% --bind ctrl-/:toggle-preview --preview 'if [[ -d {} ]]; then eza -1 --icons=auto --color=always -- {}; else head -n 200 -- {}; fi'"
else
  export FZF_ALT_C_OPTS='--tmux 80%,60%'
  export FZF_CTRL_T_OPTS='--tmux 80%,60%'
fi
