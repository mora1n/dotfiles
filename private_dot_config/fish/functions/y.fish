function y
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX"); or return
    env -u NO_COLOR yazi $argv --cwd-file="$tmp"
    set -l yazi_exit $status
    if test $yazi_exit -eq 0 -a -s "$tmp"
        if read -z cwd < "$tmp"; and test -n "$cwd" -a "$cwd" != "$PWD"
            builtin cd -- "$cwd"
        end
    end
    command rm -f -- "$tmp"
    return $yazi_exit
end
