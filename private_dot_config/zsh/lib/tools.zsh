# Deferred runtime integrations (zoxide, fnm, tmux env) and lazy helpers.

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

_zsh_init_zoxide
_zsh_init_fnm
[[ -n ${TMUX-} && -n ${TMUX_PANE-} ]] && tmux-sync-env
true
