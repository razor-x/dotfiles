#!/usr/bin/env fish

if type --query gh
    # Prefer SSH for git operations.
    gh config set git_protocol ssh
    or return 1

    # Reset all aliases.
    gh alias delete --all
    or return 1

    # Merge pull requests and delete the source branch.
    gh alias set --clobber m 'pr merge --merge --delete-branch'
    or return 1
    gh alias set --clobber ma 'pr merge --merge --delete-branch --auto'
    or return 1
    gh alias set --clobber ms 'pr merge --squash --delete-branch'
    or return 1
    gh alias set --clobber msa 'pr merge --squash --delete-branch --auto'
    or return 1
    gh alias set --clobber mr 'pr merge --rebase --delete-branch'
    or return 1
    gh alias set --clobber mra 'pr merge --rebase --delete-branch --auto'
    or return 1

    # Push the current branch and create a pull request.
    gh alias set --clobber c '!git push --quiet && gh pr create --fill "$@"'
    or return 1
    gh alias set --clobber cd \
        '!git push --quiet && gh pr create --fill --draft "$@"'
    or return 1

    gh alias set --clobber v 'pr view'
    or return 1
    gh alias set --clobber x 'pr view --web'
    or return 1
    gh alias set --clobber r 'pr ready'
    or return 1
    gh alias set --clobber s 'pr checks'
    or return 1
    gh alias set --clobber w 'pr checks --watch'
    or return 1
    gh alias set --clobber err 'run view --log-failed'
    or return 1
    gh alias set --clobber diff 'pr diff'
    or return 1
    gh alias set --clobber close \
        '!gh pr close "$(git branch --show-current)" "$@"'
    or return 1

    gh alias set --clobber dash '!gh-dash "$@"'
    or return 1
    gh alias set --clobber d '!gh-dash "$@"'
    or return 1

    # Clone repo.
    gh alias set --clobber clone 'repo clone'
    or return 1

    # Cut a new version via GitHub Actions.
    gh alias set --clobber ver \
        'workflow run version.yml --raw-field version="$1"'
    or return 1

    # Manage git remotes and keep upstream (or origin) as gh default repo.
    gh alias set --clobber remote '!f() {
        if [ "$1" = add ] && [ "$#" -eq 3 ]; then
            case "$3" in
                *://*|git@*:*|/*) url="$3" ;;
                */*) url=$(gh repo view "$3" --json sshUrl --jq .sshUrl) || return ;;
                *) url="$3" ;;
            esac
            git remote add "$2" "$url" || return
        else
            git remote "$@" || return
        fi

        if git config --get remote.upstream.url >/dev/null; then
            default=upstream
        elif git config --get remote.origin.url >/dev/null; then
            default=origin
        else
            return
        fi

        gh repo set-default "$default"
    }; f "$@"'
else
    echo 'Cannot setup GitHub CLI: gh not found.'
    return 1
end
