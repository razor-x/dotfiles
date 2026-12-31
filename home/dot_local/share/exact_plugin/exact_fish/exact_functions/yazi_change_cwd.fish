# https://yazi-rs.github.io/docs/quick-start#shell-wrapper
function yazi_change_cwd \
    --wraps yazi \
    --description 'Change the current working directory when exiting Yazi'

    set --function tmp (mktemp --tmpdir 'yazi-cwd.XXXXXX')
    or return "$status"
    yazi $argv --cwd-file="$tmp"
    set --function result $status
    set --function cwd
    if test "$result" -eq 0; and test -s "$tmp"
        read --function --null cwd <"$tmp"
        set result $status
    end
    rm --force -- "$tmp"
    or return "$status"
    if test "$result" -ne 0
        return "$result"
    end
    if test -n "$cwd"; and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
end
