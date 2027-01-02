function zellij_fzf_session \
    --description 'Pick a Zellij session or create one named after the query'

    set --function sessions (zellij list-sessions --short 2>&1)
    if test $status -ne 0
        if test "$sessions" != 'No active zellij sessions found.'
            echo "$sessions" >&2
            return 1
        end
        set sessions
    end

    set --function names "$(string join \n -- $sessions)"
    set --function choice (printf '%s\n' $sessions '+ New session' \
        | env ZELLIJ_SESSIONS="$names" fzf --disabled --print-query \
            --no-multi --prompt 'Zellij session> ' --with-shell 'sh -c' \
            --bind 'change:reload:printf "%s" "$ZELLIJ_SESSIONS" \
                | fzf --filter={q}; echo "+ New session"')
    set --query choice[2]; or return

    if test "$choice[2]" != '+ New session'
        zellij attach "$choice[2]"
    else if test -n "$choice[1]"
        zellij --session="$choice[1]"
    else
        zellij
    end
end
