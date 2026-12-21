function fzf_search_directory \
    --description 'Search hidden files inside Git worktrees with fzf'

    if git rev-parse --show-toplevel &>/dev/null
        set --function --export fzf_fd_opts $fzf_fd_opts --hidden
    end
    _fzf_search_directory
end
