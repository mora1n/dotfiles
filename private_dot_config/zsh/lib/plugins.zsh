# Deferred plugin settings, completion styles, and uv/uvx completion cache.
# Runs first inside zsh-defer before tab-title, color, completion, and ZLE plugins.

# Refresh uv/uvx completions only when their binaries change (0 forks normally).
if (( ${+commands[uv]} )) && [[ ! -s $ZSH_CACHE_DIR/completions/_uv || ${commands[uv]} -nt $ZSH_CACHE_DIR/completions/_uv ]]; then
  command mkdir -p -- "$ZSH_CACHE_DIR/completions"
  uv generate-shell-completion zsh >! "$ZSH_CACHE_DIR/completions/_uv"
fi
if (( ${+commands[uvx]} )) && [[ ! -s $ZSH_CACHE_DIR/completions/_uvx || ${commands[uvx]} -nt $ZSH_CACHE_DIR/completions/_uvx ]]; then
  command mkdir -p -- "$ZSH_CACHE_DIR/completions"
  uvx --generate-shell-completion zsh >! "$ZSH_CACHE_DIR/completions/_uvx"
fi

# Tab title (covers Ghostty, Alacritty, xterm, tmux).
ZSH_TAB_TITLE_ADDITIONAL_TERMS='alacritty'

# Zephyr color and completion.
zstyle ':zephyr:plugin:color:alias' skip 'yes'
zstyle ':zephyr:plugin:completion' use-cache 'yes'
zstyle ':zephyr:plugin:completion' immediate 'yes'

# Completion and fzf-tab (Dracula palette + eza preview + tmux popup).
typeset -g _dracula_fzf_colors='fg:#f8f8f2,bg:#282a36,hl:#bd93f9,fg+:#f8f8f2,bg+:#44475a,hl:#bd93f9,info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6,marker:#ff79c6,spinner:#ffb86c,header:#6272a4'

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR/zcompcache"
zstyle ':completion:*' menu no
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'

zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
zstyle ':fzf-tab:*' popup-min-size 50 12
zstyle ':fzf-tab:*' fzf-flags --color="$_dracula_fzf_colors" ${TMUX:+--no-border}
(( ${+commands[eza]} )) &&
  zstyle ':fzf-tab:complete:(cd|__zoxide_z):*' fzf-preview 'eza -1 --icons=auto --color=always $realpath'

# ZLE plugins: vi-mode, autosuggestions, history-substring-search.
ZVM_INIT_MODE=sourcing
ZVM_KEYTIMEOUT=0.01
ZVM_CURSOR_STYLE_ENABLED=true
ZVM_INSERT_MODE_CURSOR=$'\e[5 q'
ZVM_NORMAL_MODE_CURSOR=$'\e[1 q'
ZVM_READKEY_ENGINE=zle

ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=60
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_STRATEGY=(match_prev_cmd history)
HISTORY_SUBSTRING_SEARCH_PREFIXED=1
