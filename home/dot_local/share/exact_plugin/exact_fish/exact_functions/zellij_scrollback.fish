function zellij_scrollback \
    --description 'Save the Zellij scrollback and view it'

    set --function zellij_dump '/tmp/zellij_scrollback.dump.txt'

    if not test -f "$zellij_dump"
        echo 'Already saved and viewed the last dump, press Ctrl-C to close...'
        return 1
    end

    set --function now (date +"%Y-%m-%dT%H:%M:%S.%3N%:z")
    or return "$status"
    set --function zellij_scrollback "$HOME/scrollback.$now.txt"
    mv "$zellij_dump" "$zellij_scrollback"
    or return "$status"

    # Set the scrollback pager to use less -r to render Nerd Font symbols.
    # The -r option cannot be set in a LESS environment variable.
    less -r +G --chop-long-lines "$zellij_scrollback"
    set --function result $status
    echo "$zellij_scrollback"
    or return "$status"
    return "$result"
end
