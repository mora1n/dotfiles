# fnm configuration for fish shell
# Auto-loaded from conf.d directory

if type -q fnm
    fnm env --use-on-cd --corepack-enabled --shell fish | source
end
