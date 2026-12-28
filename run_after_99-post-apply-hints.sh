#!/usr/bin/env bash

set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"

declare -a hints=()

add_hint() {
  hints+=("  - $1 -> $2")
}

check_zsh() {
  local plugins_txt="$config_dir/zsh/plugins.txt"
  local antidote_entry="$config_dir/zsh/.antidote/antidote.zsh"
  local bundle="$cache_dir/zsh/antidote_plugins.zsh"

  [[ -r "$plugins_txt" ]] || return 0
  if [[ ! -r "$antidote_entry" || ! -s "$bundle" ]]; then
    add_hint "Zsh plugins (Antidote) not initialized" "zsh ~/.config/zsh/bootstrap.zsh"
  elif [[ "$plugins_txt" -nt "$bundle" ]]; then
    add_hint "Zsh plugins.txt changed" "zsh ~/.config/zsh/bootstrap.zsh"
  fi
}

check_yazi() {
  local pkg_toml="$config_dir/yazi/package.toml"
  [[ -r "$pkg_toml" ]] || return 0

  local section="" line use_val name target
  local -a missing=()

  while IFS= read -r line; do
    case "$line" in
      '[[plugin.deps]]'*) section="plugins" ;;
      '[[flavor.deps]]'*) section="flavors" ;;
      use\ =\ \"*\"*)
        [[ -n "$section" ]] || continue
        use_val="${line#*\"}"
        use_val="${use_val%%\"*}"
        name="${use_val##*:}"
        name="${name##*/}"
        name="${name%.yazi}"
        target="$config_dir/yazi/$section/$name.yazi"
        [[ -d "$target" ]] || missing+=("$name")
        ;;
    esac
  done < "$pkg_toml"

  if (( ${#missing[@]} > 0 )); then
    local joined
    printf -v joined '%s, ' "${missing[@]}"
    add_hint "Yazi packages missing (${joined%, })" "ya pkg install"
  fi
}

check_tmux() {
  local plugins_conf="$config_dir/tmux/conf.d/40-plugins.tmux"
  local plugin_dir="$config_dir/tmux/plugins"
  [[ -r "$plugins_conf" ]] || return 0

  local line spec name
  local -a missing=()

  while IFS= read -r line; do
    [[ "$line" == set\ -g\ @plugin\ \"*\"* ]] || continue
    spec="${line#*\"}"
    spec="${spec%%\"*}"
    name="${spec##*/}"
    name="${name%.git}"
    [[ -d "$plugin_dir/$name" ]] || missing+=("$name")
  done < "$plugins_conf"

  if (( ${#missing[@]} > 0 )); then
    local joined
    printf -v joined '%s, ' "${missing[@]}"
    add_hint "tmux plugins missing (${joined%, })" "~/.config/tmux/scripts/bootstrap-plugins.sh"
  fi
}

check_nvim() {
  if [[ ! -r "$config_dir/nvim/init.lua" ]]; then
    add_hint "Neovim config not cloned" "git clone git@github.com:mora1n/nvim.git ~/.config/nvim"
  fi
}

check_zsh
check_yazi
check_tmux
check_nvim

if (( ${#hints[@]} > 0 )); then
  printf '\n[chezmoi] External dependencies require action:\n' >&2
  printf '%s\n' "${hints[@]}" >&2
fi
