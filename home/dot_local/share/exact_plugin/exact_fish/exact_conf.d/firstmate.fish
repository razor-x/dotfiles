if status is-interactive
    set --local init "$(mise exec -- firstmate init fish)"
    or return "$status"
    printf %s "$init" | source
end
