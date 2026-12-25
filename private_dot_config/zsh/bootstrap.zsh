#!/usr/bin/env zsh
# Install Antidote, bundle plugins into a static script, and compile bytecode.

_bootstrap_antidote() {
  emulate -L zsh
  setopt local_options extended_glob

  local antidote_dir=${ANTIDOTE_DIR:-$HOME/.config/zsh/.antidote}
  local plugins_txt=$HOME/.config/zsh/plugins.txt
  local cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
  local static_file=$cache_dir/antidote_plugins.zsh
  local tmp_file plugin_file

  if [[ ! -r $plugins_txt ]]; then
    print -u2 "Missing Antidote plugins file: $plugins_txt"
    return 1
  fi
  command mkdir -p -- "${antidote_dir:h}" "$cache_dir/completions" || return

  if [[ ! -r $antidote_dir/antidote.zsh ]]; then
    command git clone --depth=1 \
      'https://github.com/mattmc3/antidote.git' "$antidote_dir" || return
  fi

  export ANTIDOTE_HOME=$cache_dir/antidote
  zstyle ':antidote:bundle' use-friendly-names 'yes'
  zstyle ':antidote:bundle:*' zcompile 'yes'
  zstyle ':antidote:static' zcompile 'yes'

  source "$antidote_dir/antidote.zsh" || return

  tmp_file=$(mktemp "$cache_dir/.antidote_plugins.XXXXXX") || return
  {
    antidote bundle < "$plugins_txt" >| "$tmp_file" || return
    command mv -f -- "$tmp_file" "$static_file" || return
  } always {
    [[ -e $tmp_file ]] && command rm -f -- "$tmp_file"
  }

  zcompile -UR -- "$static_file" || return
  for plugin_file in \
    "$HOME/.config/zsh/lib"/*.zsh(N-.) \
    "$ANTIDOTE_HOME"/*/(^*test*/)#*.zsh(|-theme)(N-.); do
    [[ $plugin_file.zwc -nt $plugin_file ]] || zcompile -UR -- "$plugin_file"
  done

  print 'Antidote is ready. Start a new Zsh session to load the configuration.'
}

_bootstrap_antidote "$@"
