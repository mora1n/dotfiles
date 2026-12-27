# Vi, FZF, history search, and shift-select keybindings.
# Loaded before zsh-vi-mode (ZVM_INIT_MODE=sourcing) inside zsh-defer.

_configure_vi_keybindings() {
  local key widget

  if (( ${+widgets[fzf-file-widget]} )); then
    bindkey -M viins -r '^T' '\ec' 2>/dev/null || true
    bindkey -M vicmd -r '^T' '\ec' 2>/dev/null || true
    for key widget in '\ef' fzf-file-widget '\ed' fzf-cd-widget '^R' fzf-history-widget; do
      zvm_bindkey viins "$key" "$widget"
      zvm_bindkey vicmd "$key" "$widget"
    done
  fi

  for key in '^[[A' ${terminfo[kcuu1]:-}; do
    [[ -n $key ]] && zvm_bindkey viins "$key" history-substring-search-up
  done
  for key in '^[[B' ${terminfo[kcud1]:-}; do
    [[ -n $key ]] && zvm_bindkey viins "$key" history-substring-search-down
  done
  zvm_bindkey vicmd 'k' history-substring-search-up
  zvm_bindkey vicmd 'j' history-substring-search-down

  for key widget in \
    '^[[1;5C' forward-word      '^[^[[C' forward-word \
    '^[[1;5D' backward-word     '^[^[[D' backward-word \
    '^[[H'    beginning-of-line '^[[1~'  beginning-of-line '^A' beginning-of-line \
    '^[[F'    end-of-line       '^[[4~'  end-of-line       '^E' end-of-line \
    "${terminfo[khome]:-}" beginning-of-line "${terminfo[kend]:-}" end-of-line \
    "${terminfo[kRIT]:-^[[1;2C}" shift-select::forward-char \
    "${terminfo[kLFT]:-^[[1;2D}" shift-select::backward-char \
    "${terminfo[kri]:-^[[1;2A}"  shift-select::up-line \
    "${terminfo[kind]:-^[[1;2B}" shift-select::down-line \
    "${terminfo[kHOM]:-^[[1;2H}" shift-select::beginning-of-line \
    "${terminfo[kEND]:-^[[1;2F}" shift-select::end-of-line \
    '^[[1;6C' shift-select::forward-word \
    '^[[1;6D' shift-select::backward-word \
    '^[[1;6H' shift-select::beginning-of-buffer \
    '^[[1;6F' shift-select::end-of-buffer
  do
    [[ -n $key ]] && zvm_bindkey viins "$key" "$widget"
  done

  (( $+functions[_zsh_autosuggest_bind_widgets] )) && _zsh_autosuggest_bind_widgets
}

zvm_after_init_commands+=(_configure_vi_keybindings)
zvm_after_lazy_keybindings_commands+=(_configure_vi_keybindings)
