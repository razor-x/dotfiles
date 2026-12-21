function rg \
    --wraps rg \
    --description 'Wrap ripgrep to search hidden files when inside a git repository'

    if git rev-parse --show-toplevel &>/dev/null
        set --prepend argv --hidden
    end
    command rg $argv
end
