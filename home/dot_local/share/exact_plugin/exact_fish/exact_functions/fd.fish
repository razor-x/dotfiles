function fd \
    --wraps fd \
    --description 'Search hidden files inside Git worktrees'

    if git rev-parse --show-toplevel &>/dev/null
        set --prepend argv --hidden
    end
    command fd $argv
end
