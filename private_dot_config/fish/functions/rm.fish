function rm
    if not command -q realpath
        echo 'rm: realpath is required by the deletion guard' >&2
        return 1
    end

    set -l targets
    set -l end_options 0
    for arg in $argv
        if test $end_options -eq 0
            if test "$arg" = --
                set end_options 1
                continue
            else if string match -qr '^-.+' -- "$arg"
                continue
            end
            set end_options 1
        end
        set -a targets "$arg"
    end

    for target in $targets
        set -l normalized (realpath -s -m -- "$target")
        if test $status -ne 0
            echo "rm: cannot resolve path: $target" >&2
            return 1
        end
        if not string match -q '/home/morain/*' -- "$normalized"; and test "$normalized" != /tmp; and not string match -q '/tmp/*' -- "$normalized"
            echo "rm: deletion outside allowed paths is blocked: $target" >&2
            return 1
        end
    end

    command rm $argv
end
