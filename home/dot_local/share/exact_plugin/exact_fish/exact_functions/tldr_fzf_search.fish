function tldr_fzf_search \
    --description 'Browse tldr pages with fzf'

    set --function page (tldr --list | fzf --no-multi \
        --preview 'tldr --no-auto-update --color always -- {}')
    set --query page[1]; or return
    tldr --no-auto-update -- "$page"
end
