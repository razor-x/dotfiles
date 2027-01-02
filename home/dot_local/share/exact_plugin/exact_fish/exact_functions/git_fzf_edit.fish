function git_fzf_edit \
    --description 'Pick changed files to edit with fzf'

    set --function editor $VISUAL $EDITOR nvim
    set --function root (git rev-parse --show-toplevel 2>/dev/null)
    if not set --query root[1]
        "$editor[1]"
        return
    end

    set --function changes (git status --porcelain=v1 --null --no-renames \
        --untracked-files=all --ignore-submodules=all | string split0)
    test "$pipestatus[1]" = 0; or return 1
    set --function files
    for entry in $changes
        string match --quiet 'D *' -- "$entry"; and continue
        set --function file (string sub --start 4 -- "$entry")
        if test -f "$root/$file"
            set --append files "$entry"
        end
    end
    if not set --query files[1]
        "$editor[1]"
        return
    end

    set --function selected (string join0 -- $files \
        | env --chdir="$root" fzf --read0 --print0 --multi \
        --bind ctrl-a:select-all --with-shell 'sh -c' --preview '
            entry={}
            file=${entry#???}
            if [ "${entry%% *}" = "??" ]; then
                bat --color=always --paging=never -- "$file"
            else
                export GIT_LITERAL_PATHSPECS=1
                {
                    git diff --cached -- "$file"
                    git diff -- "$file"
                } | delta --paging=never
            fi' | string split0)
    set --query selected[1]; or return
    set --function paths (string sub --start 4 -- $selected)
    "$editor[1]" -- "$root"/$paths
end
