if status is-interactive
    # Navigation and listing
    alias d yazi_change_cwd
    alias l 'eza -l'
    alias ll 'eza -1'
    alias la 'eza -la'
    alias ls eza
    alias lsp list_paginate

    # Search
    abbr f fd

    abbr a rg # Ag
    abbr aa batgrep

    # Editing
    if set --query VISUAL
        abbr e "$VISUAL"
    else if set --query EDITOR
        abbr e "$EDITOR"
    end
    alias ee git_fzf_edit

    # Viewing and copying
    abbr c bat -pP # Cat
    abbr cc copy_file_to_clipboard

    abbr v bat
    abbr vv prettybat
    abbr md glow --tui
    abbr dif delta

    # File operations
    abbr x ouch d # eXtract

    abbr chmodx chmod u+x
    abbr rmf rm -rf

    # Help
    abbr t tldr
    alias tt tldr_fzf_search
    abbr --add --position anywhere -- --help '--help | bat -plhelp'

    # Git
    abbr gg gitui
    abbr gcd 'cd (git root)'
    abbr gs 'git switch-or-create'
    abbr gsk 'git stack'
    abbr --erase gsd
    alias gsd git_find_replace
    abbr gd! git discard
    abbr gdpr 'git diff (git merge-base main HEAD)'
    abbr grm! git rm -rf

    abbr gk git stash
    abbr gkk git stash show --patch
    abbr gka git stash apply
    abbr gkp git stash pop
    abbr gkl git stash list
    abbr gkd git stash drop
    abbr gkc! git stash clear

    abbr gfup git fetch --no-tags --no-prune-tags upstream
    abbr gfmk git -c fetch.prune=false -c fetch.pruneTags=false \
        fetch --no-tags makenew

    # Worktrees
    abbr w wt
    abbr ww 'wt switch'
    abbr ws 'wt switch-or-create'

    # Development
    abbr m mise
    abbr mm mise run --multi
    abbr j just
    abbr jj just --choose
    alias srv serve

    # Package managers
    abbr np npm
    abbr nr npm run
    abbr pn pnpm
    abbr pnr pnpm run

    # HTTP and data
    abbr h xh
    alias hh xh_fzf_session
    abbr dl xh -d
    abbr jq jaq

    # Agents
    abbr pi pi-nono
    abbr p pi-nono
    abbr pp pi-nono --continue
    abbr fm firstmate
    abbr fms firstmate station

    # Terminal
    alias mx zellij_fzf_session # MultipleX

    abbr mon zenith
    abbr rec t-rec

    # Date and time
    alias now 'date +"%Y-%m-%dT%H:%M:%S.%3N%:z"'
    alias nowutc 'date --utc +"%Y-%m-%dT%H:%M:%S.%3N%:z"'
    alias nowz 'date --utc +"%Y-%m-%dT%H:%M:%S.%3NZ"'
    alias today 'date --iso-8601=date'

    # Dotfiles
    abbr dotfiles cd "(chezmoi source-path)"
    alias dotupg 'chezmoi update --apply --init'
    if set --query ACONFMGR_CONFIG
        abbr archrc cd "$ACONFMGR_CONFIG/.."
    end

    # Themes
    if type --query kitty; and type --query kitten
        alias theme_kitty 'kitten themes --reload-in=all'
    end
    alias theme_fish 'fish_config theme choose'

    # Arch Linux
    if type --query aura
        abbr pacman aura
        alias pacin arch_package_fzf_install
        alias pacrem arch_package_fzf_remove
        alias pacdelta 'DIFFPROG=delta pacdiff --sudo'
        abbr pacmir aura -Syy
        abbr pacins aura -U
        abbr pacupg aura -Syu
        abbr paclean aura -Sc
        abbr aurin aura -A
        abbr aurupg aura -Au
        abbr mirrorupg systemctl restart reflector.service
    end

    abbr unfaillock faillock --user "$USER" --reset
end
