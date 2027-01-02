local_bin := "home/dot_local/exact_bin"
local_libexec := "home/dot_local/exact_libexec"
ncu_version := "23.1.1"
pi_extensions := "home/dot_config/pi/extensions/exact_local"

default: apply

init:
    chezmoi init --apply --source ~/config/dotfiles razor-x

apply:
    chezmoi apply --init --source {{ justfile_directory() }}

update:
    chezmoi update --apply --init

repository-sync:
    "$HOME/.local/libexec/repository-sync"

watch:
    watchexec --watch $(chezmoi source-path) -- chezmoi apply --init --force --source {{ justfile_directory() }}

generate:
    chezmoi generate install.sh > bootstrap.sh
    sd '^set -eu$' 'set -o errexit -o nounset' bootstrap.sh
    sd 'init --apply' 'init --force --keep-going --apply' bootstrap.sh
    fish --command 'format bootstrap.sh'

reset:
    chezmoi state delete-bucket --bucket=scriptState;
    chezmoi state delete-bucket --bucket=entryState;
    rm --recursive --force ~/.config/fish
    chezmoi apply --init

capture-pi-ui:
    ./tools/capture_pi_ui.py

upgrade-biome:
    biome migrate --write
    biome check --write --unsafe .

upgrade: && upgrade-biome upgrade-externals upgrade-fish upgrade-mise upgrade-neovim upgrade-pi-extensions upgrade-pi-local upgrade-yazi

upgrade-mise:
    mise upgrade --bump --global
    mise lock --global --bump --upgrade --platform linux-x64

upgrade-neovim:
    nvim --headless '+Lazy! update' +qall

upgrade-yazi:
    ya pkg upgrade

upgrade-externals:
    ./tools/upgrade_externals.fish

upgrade-fish:
    ./tools/upgrade_fish.fish

upgrade-pi-local: && format-pi
    ./tools/upgrade_pi_local.fish

[working-directory('./home/dot_config/pi/exact_npm')]
upgrade-pi-extensions:
    @latest=$(npm view npm-check-updates version) && \
      if [ "$latest" != '{{ ncu_version }}' ]; then \
        printf '\n%s\n  Pinned: %s\n  Latest: %s\n%s\n\n' \
          'ERROR: npm-check-updates version mismatch. Extension upgrades stopped.' \
          '{{ ncu_version }}' "$latest" \
          'Update ncu_version in justfile, then rerun the upgrade.' >&2; \
        exit 1; \
      fi
    npx --yes --package npm-check-updates@{{ ncu_version }} -- ncu --minimal --upgrade
    npm update

format-pi:
    npm --prefix {{ pi_extensions }} run format

check-pi:
    npm --prefix {{ pi_extensions }} run check

format-nvim:
    stylua home/dot_config/exact_nvim

check-nvim:
    stylua --check home/dot_config/exact_nvim
    fd --type f --extension lua . home/dot_config/exact_nvim/tests \
      --exec nvim --clean --headless -l {}

format-tools:
    ruff format $(git ls-files 'tools/*.py' 'tools/*.pyi' 'tools/*.ipynb')
    ruff check --fix $(git ls-files 'tools/*.py' 'tools/*.pyi' 'tools/*.ipynb')

check-tools:
    ruff format --check $(git ls-files 'tools/*.py' 'tools/*.pyi' 'tools/*.ipynb')
    python -m unittest discover --start-directory tools --verbose

format:
    MISE_OVERRIDE_CONFIG_FILENAMES=_mise.toml mise --cd home/dot_config/exact_mise fmt
    just --fmt
    cljfmt fix $(git ls-files '*.clj')
    biome check --write --unsafe .
    fish_indent --write \
      $(git ls-files '*.fish' 'home/.chezmoiscripts/*.fish.tmpl') \
      $(rg --files-with-matches --multiline \
        '\A#![^\n]*\bfish\b' {{ local_bin }} {{ local_libexec }})
    stylua $(git ls-files '*.lua')
    tombi format $(git ls-files '*.toml' ':!:**/modify_*' ':!:home/dot_config/exact_mise/**')
    rumdl check --fix $(git ls-files '*.md' ':!:**/skills/**')
    ruff format $(git ls-files '*.py' '*.pyi' '*.ipynb')
    ruff check --fix $(git ls-files '*.py' '*.pyi' '*.ipynb')
    shfmt --write \
      $(git ls-files '*.sh') {{ local_libexec }}/*.sh.tmpl \
      {{ local_bin }} {{ local_libexec }}

check: check-static check-config test

check-static:
    MISE_OVERRIDE_CONFIG_FILENAMES=_mise.toml mise --cd home/dot_config/exact_mise fmt --check
    just --fmt --check
    cljfmt check $(git ls-files '*.clj')
    biome check .
    fish_indent --check \
      $(git ls-files '*.fish' 'home/.chezmoiscripts/*.fish.tmpl') \
      $(rg --files-with-matches --multiline \
        '\A#![^\n]*\bfish\b' {{ local_bin }} {{ local_libexec }})
    stylua --check $(git ls-files '*.lua')
    tombi format --check $(git ls-files '*.toml' ':!:**/modify_*' ':!:home/dot_config/exact_mise/**')
    rumdl check $(git ls-files '*.md' ':!:**/skills/**')
    rumdl fmt --check --only-code-block-tools \
      $(git ls-files '*.md' ':!:**/skills/**')
    ruff format --check $(git ls-files '*.py' '*.pyi' '*.ipynb')
    shfmt --diff \
      $(git ls-files '*.sh') {{ local_libexec }}/*.sh.tmpl \
      {{ local_bin }} {{ local_libexec }}
    shellcheck $(shfmt --find {{ local_bin }} {{ local_libexec }}) \
      {{ local_libexec }}/*.sh.tmpl
    npm --prefix {{ pi_extensions }} run typecheck
    npm --prefix {{ pi_extensions }} run lint

check-config:
    ./tools/check_configs.fish

test:
    fd --type f --extension lua . home/dot_config/exact_nvim/tests \
      --exec nvim --clean --headless -l {}
    npm --prefix {{ pi_extensions }} run test
    fd --type f --glob 'test*.py' \
      --exec python -m unittest discover --start-directory {//} --pattern {/} --verbose
