#!/usr/bin/env -S fish --no-config

set --local directory (mktemp --directory)
or exit 1

function cleanup --on-event fish_exit --inherit-variable directory
    rm --recursive --force -- "$directory"
end

set --local --export HOME "$directory"
set --local --export XDG_CONFIG_HOME "$HOME/.config"
set --local --export XDG_RUNTIME_DIR "$directory"

if command --query mango
    echo 'Checking Mango'
    set --local config "$directory/config.toml"
    chezmoi cat --source . "$XDG_CONFIG_HOME/mango/config.toml" >"$config"
    or exit 1
    mango -p -c "$config"
    or exit 1
else
    echo 'Skipping Mango: not installed.'
end

if command --query sway
    echo 'Checking Sway'
    set --local config "$directory/config"
    chezmoi cat --source . "$XDG_CONFIG_HOME/sway/config" >"$config"
    or exit 1
    WLR_BACKENDS=headless WLR_RENDERER=pixman sway --validate --config "$config"
    or exit 1
else
    echo 'Skipping Sway: not installed.'
end

if command --query fuzzel
    echo 'Checking Fuzzel'
    set --local config "$directory/fuzzel.ini"
    chezmoi cat --source . "$XDG_CONFIG_HOME/fuzzel/fuzzel.ini" >"$config"
    or exit 1
    fuzzel --check-config --config "$config"
    or exit 1
else
    echo 'Skipping Fuzzel: not installed.'
end
