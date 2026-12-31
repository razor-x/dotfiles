function execute-in-stack \
    --description 'Executes the current commandline in stacked (fullscreen) layout native to the current terminal emulator (if supported); restores layout on exit'

    commandline --function expand-abbr
    set --function cmd (commandline | string collect)

    if set --query KITTY_PID; and type --query kitty; and test -n "$cmd"
        commandline --replace ''

        kitty @ goto-layout stack
        or return "$status"
        fish --interactive --command "$cmd"
        set --function result $status
        kitty @ last-used-layout
        or return "$status"
        return "$result"
    else
        commandline --function execute
    end
end
