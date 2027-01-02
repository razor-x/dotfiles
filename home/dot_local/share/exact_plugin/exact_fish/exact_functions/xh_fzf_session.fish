function xh_fzf_session \
    --description 'Pick a saved xh session and prepare a request'

    if test -n "$XH_CONFIG_DIR"
        set --function config "$XH_CONFIG_DIR"
    else if test -n "$XDG_CONFIG_HOME"
        set --function config "$XDG_CONFIG_HOME/xh"
    else
        set --function config "$HOME/.config/xh"
    end

    set --function sessions "$config"/sessions/*/*.json
    if not set --query sessions[1]
        echo 'No saved xh sessions.' >&2
        return 1
    end

    set --function session (string replace -- "$config/sessions/" '' $sessions \
        | fzf --no-multi --prompt 'xh session> ')
    set --query session[1]; or return

    set --function name (path basename --no-extension -- "$session")
    set --function host (path dirname -- "$session" \
        | string replace --regex '_(\d+)$' ':$1')
    set --function args (string escape -- "$name" "https://$host/")
    commandline --replace -- "xh --session $args"
end
