function git_find_replace \
    --wraps sd \
    --description 'Find and replace with sd in all non-binary files tracked by git'

    set --function files (git -c grep.fallbackToNoIndex=false grep --null \
        --no-full-name --files-with-matches '.' | string split0)
    string match --quiet --invert 0 $pipestatus; and return 1
    sd $argv ./$files
end
