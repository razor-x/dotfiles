if status is-interactive
    # Ag
    abbr a rg
    abbr aa batgrep

    # dir
    # abbr d d

    # edit
    if set --query EDITOR
        abbr e "$EDITOR"
    end
    if set --query VISUAL
        abbr e "$VISUAL"
    end
    alias ee git_fzf_edit

    # list
    alias l 'eza -l'
    alias ll 'eza -1'
    alias la 'eza -la'
    alias ls eza
    alias lsp list_paginate

    # eXtract
    abbr x ouch d

    # view
    abbr v bat
    # TODO: Abbr or alias once format can handle read from file to stdout
    # abbr vv format foo.ext | bat
    abbr vv prettybat

    # find
    abbr f fd
    # TODO: make abbv work like this
    # abbr ff fd ... -X bat

    # Cat
    abbr c bat -pP
    abbr cc copy_file_to_clipboard

    # MultipleX
    abbr mx zellij

    # tldr
    abbr t tldr
    alias tt tldr_fzf_search

    # monitor
    abbr mon zenith

    abbr dl xh -d
    abbr dif delta

    abbr gg gitui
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
    abbr --erase gsd
    alias gsd git_find_replace
    abbr gcd 'cd (git root)'
    abbr gs 'git switch-or-create'
    abbr gsk 'git stack'
    abbr w wt
    abbr ww 'wt switch'
    abbr ws 'wt switch-or-create'

    # Colorize help text using bat.
    # https://github.com/sharkdp/bat#highlighting---help-messages
    abbr --add --position anywhere -- --help '--help | bat -plhelp'

    abbr rmf rm -rf

    alias d yazi_change_cwd

    abbr np npm
    abbr nr npm run
    abbr pn pnpm
    abbr pnr pnpm run

    abbr md glow --tui

    abbr rec t-rec

    abbr m mise
    abbr mm mise run --multi
    abbr j just
    abbr jj just --choose

    abbr h xh
    alias hh xh_fzf_session

    abbr gfup git fetch --no-tags --no-prune-tags upstream
    abbr gfmk git -c fetch.prune=false -c fetch.pruneTags=false fetch --no-tags makenew

    if set --query ACONFMGR_CONFIG
        abbr archrc cd "$ACONFMGR_CONFIG/.."
    end

    abbr jq jaq

    abbr pi pi-nono
    abbr p pi-nono
    abbr pp pi-nono --continue

    abbr dotfiles cd "(chezmoi source-path)"
    alias dotupg 'chezmoi update --apply --init'

    alias now='date +"%Y-%m-%dT%H:%M:%S.%3N%:z"'
    alias nowutc='date --utc +"%Y-%m-%dT%H:%M:%S.%3N%:z"'
    alias nowz='date --utc +"%Y-%m-%dT%H:%M:%S.%3NZ"'
    alias today='date --iso-8601=date'

    if type --query kitty; and type --query kitten
        alias theme_kitty='kitten themes --reload-in=all'
    end
    alias theme_fish='fish_config theme choose'

    # TODO: Port more abbr and functions.
    # https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/archlinux/archlinux.plugin.zsh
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

    abbr chmodx chmod u+x

    alias srv serve

    abbr fm firstmate
    abbr fms firstmate station

    # Set fifc editor.
    if set --query VISUAL; and test -n "$VISUAL"
        set --export fifc_editor $VISUAL
    end
end
