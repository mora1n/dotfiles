# Deferred CLI tool integrations and on-demand helpers.

_zsh_init_fzf_opts() {
  if (( ${+commands[fzf]} && ${+widgets[fzf-file-widget]} )); then
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --bind=ctrl-k:kill-line --color=$_dracula_fzf_colors"
    if (( ${+commands[fd]} )); then
      export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
      export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
      export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    fi
    if (( ${+commands[eza]} )); then
      # Zim's -1F preview lets eza consume the directory as --classify's value.
      export FZF_CTRL_T_OPTS=${FZF_CTRL_T_OPTS// -1F / -1 --classify=always -- }
      export FZF_ALT_C_OPTS=${FZF_ALT_C_OPTS// -1F / -1 --classify=always -- }
    fi
  fi
  unset _dracula_fzf_colors
}

_zsh_init_zoxide() {
  (( ${+commands[zoxide]} )) && _zsh_source_cached zoxide "${commands[zoxide]}" zoxide init zsh
}

_zsh_init_fnm() {
  (( ${+commands[fnm]} )) || return 0
  local fnm_init
  fnm_init=$(fnm env --use-on-cd --corepack-enabled --shell zsh) || return
  eval "$fnm_init"
}

tmux-sync-env() {
  [[ -n ${TMUX-} && -n ${TMUX_PANE-} ]] || return 0
  local tmux_env
  tmux_env=$(tmux show-environment -s -t "$TMUX_PANE" DISPLAY \; \
    show-environment -s -t "$TMUX_PANE" XAUTHORITY) || return
  eval "$tmux_env"
}

antidote() {
  unfunction antidote
  source "$HOME/.config/zsh/.antidote/antidote.zsh"
  antidote "$@"
}

if [[ -o zle && -t 0 ]]; then
  _zsh_init_fzf_opts
  _zsh_init_zoxide
  _zsh_init_fnm
  [[ -n ${TMUX-} && -n ${TMUX_PANE-} ]] && tmux-sync-env
else
  _zsh_init_zoxide
  _zsh_init_fnm
  [[ -n ${TMUX-} && -n ${TMUX_PANE-} ]] && tmux-sync-env
  unset _dracula_fzf_colors
fi
