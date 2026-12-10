function __firstmate_use_subcommand --description 'Test whether Firstmate still needs a subcommand'
    set --local tokens (commandline --tokens-expanded --current-process --cut-at-cursor)
    argparse --ignore-unknown 'vessel=' -- $tokens[2..-1] 2>/dev/null
    for token in $argv
        if not string match --quiet -- '-*' "$token"
            return 1
        end
    end
    return 0
end
