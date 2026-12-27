# ============================================================================
# Fish Configuration
# ============================================================================

# -- Environment and Paths ---------------------------------------------------

fish_add_path -g ~/.local/bin ~/.cargo/bin /usr/local/go/bin

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx PAGER less
set -gx LESS '-g -i -M -R -S -w -z-4'
set -gx VCPKG_ROOT "$HOME/vcpkg"
set -gx GCC_COLORS 'error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01;32:quote=01'
set -gx EZA_COLORS 'uu=36:uR=31:un=35:gu=37:da=2;34:ur=34:uw=95:ux=36:ue=36:gr=34:gw=35:gx=36:tr=34:tw=35:tx=36:xx=95:'
set -gx RIPGREP_CONFIG_PATH "$HOME/.config/ripgrep/config"
set -gx STARSHIP_CONFIG "$HOME/.config/starship/starship.toml"

status is-interactive; or return

# -- Interactive Settings and Aliases ----------------------------------------

set -g fish_greeting
fish_vi_key_bindings
set -g fish_cursor_default block
set -g fish_cursor_insert line
set -g fish_cursor_replace_one underscore
set -g fish_cursor_visual block

alias grep='grep --color=auto'
alias ls='eza --icons=auto --group-directories-first'
alias ll='ls -lh'
alias la='ls -a'
alias lla='ls -lah'
alias lt='ls --tree --level=2'
alias lg='ls -lah --git'
alias l='ls --classify=always'

# -- Timestamp-Cached Tool Integrations (0 Startup Subprocesses) -------------

set -g _fish_cache (set -q XDG_CACHE_HOME; and echo $XDG_CACHE_HOME; or echo $HOME/.cache)/fish
test -d $_fish_cache; or command mkdir -p $_fish_cache

function _fish_source_cached --argument-names name dep
    set -l cache $_fish_cache/$name.fish
    if not test -s $cache; or test (path mtime $dep) -gt (path mtime $cache)
        $argv[3..] > $cache; or return
    end
    source $cache
end

set -l _fish_comp_dir $_fish_cache/completions
if not contains -- $_fish_comp_dir $fish_complete_path
    set -gp fish_complete_path $_fish_comp_dir
end
if command -q uv
    set -l uv_bin (command -v uv)
    if not test -s $_fish_comp_dir/uv.fish; or test (path mtime $uv_bin) -gt (path mtime $_fish_comp_dir/uv.fish)
        command mkdir -p $_fish_comp_dir
        uv generate-shell-completion fish > $_fish_comp_dir/uv.fish
    end
end
if command -q uvx
    set -l uvx_bin (command -v uvx)
    if not test -s $_fish_comp_dir/uvx.fish; or test (path mtime $uvx_bin) -gt (path mtime $_fish_comp_dir/uvx.fish)
        command mkdir -p $_fish_comp_dir
        uvx --generate-shell-completion fish > $_fish_comp_dir/uvx.fish
    end
end

if command -q starship
    set -l starship_bin (command -v starship)
    _fish_source_cached starship $starship_bin starship init fish --print-full-init
end

if command -q zoxide
    _fish_source_cached zoxide (command -v zoxide) zoxide init fish
end

if command -q fzf
    _fish_source_cached fzf (command -v fzf) fzf --fish
    set -gx FZF_DEFAULT_OPTS '--height 40% --layout=reverse --border --bind=ctrl-k:kill-line --color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9,fg+:#f8f8f2,bg+:#44475a,hl:#bd93f9,info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6,marker:#ff79c6,spinner:#ffb86c,header:#6272a4'
    set -gx FZF_CTRL_R_OPTS '--tmux 80%,60%'
    set -gx FZF_COMPLETION_OPTS '--tmux 80%,60%'
    if command -q fd
        set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
        set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
        set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
    end
    if command -q eza
        set -gx FZF_ALT_C_OPTS "--tmux 80%,60% --bind ctrl-/:toggle-preview --preview 'eza --tree --level=2 --icons=auto --color=always -- {}'"
        set -gx FZF_CTRL_T_OPTS "--tmux 80%,60% --bind ctrl-/:toggle-preview --preview 'if test -d {}; eza -1 --icons=auto --color=always -- {}; else; head -n 200 -- {}; end'"
    else
        set -gx FZF_ALT_C_OPTS '--tmux 80%,60%'
        set -gx FZF_CTRL_T_OPTS '--tmux 80%,60%'
    end
    bind -e \ct
    bind -e -M insert \ct
    bind -e \ec
    bind -e -M insert \ec
    bind \ef fzf-file-widget
    bind -M insert \ef fzf-file-widget
    bind \ed fzf-cd-widget
    bind -M insert \ed fzf-cd-widget
end

functions -e _fish_source_cached
set -e _fish_cache

if command -q fnm
    fnm env --corepack-enabled --shell fish | source
end
