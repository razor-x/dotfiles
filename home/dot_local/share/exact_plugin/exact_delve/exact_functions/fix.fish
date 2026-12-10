function fix \
    --description 'Fix linter issues in a file or supported stdin with an appropriate code linter'

    argparse 'e/extension=' -- $argv
    or return

    set --function arg_count (count $argv)

    if test "$arg_count" -eq 0
        set --function use_stdin true
    else
        set --function use_stdin false
    end

    if $use_stdin
        set --function read_from_file false
    else
        set --function read_from_file true
    end

    if set --query --function _flag_extension
        if not string match --quiet '.*' "$_flag_extension"
            set --function extension ".$_flag_extension"
        else
            set --function extension "$_flag_extension"
        end
    end

    if test "$arg_count" -gt 1
        echo 'usage: fix [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and isatty stdin
        echo 'usage: fix [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and not set --query --function extension
        echo 'usage: COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "fix: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "fix: cannot fix files missing a file extension: $file" >&2
        echo "use 'fix -e EXT FILE' to fix this file" >&2
        return 1
    end

    set --function stdin_extensions \
        .css .js .jsx .ts .tsx \
        .py \
        .rb

    if $use_stdin; and not contains "$extension" $stdin_extensions
        echo "fix: fixing $extension files requires a filename" >&2
        return 2
    end

    # TODO: if $read_from_file but not $write_to_file don't --write

    switch "$extension"
        case .go
            set --function cmd golangci-lint run --fix "$file"
        case .js .jsx .ts .tsx .css
            set --function cmd biome lint --write
            if $read_from_file
                set --append cmd "$file"
            else
                set --append cmd --stdin-file-path "tmp.$extension"
            end
        case .php
            set --function cmd mago lint --fix "$file"
        case .py
            set --function cmd ruff check --fix
            if $read_from_file
                set --append cmd "$file"
            else
                set --append cmd --stdin-filename tmp.py -
            end
        case .rb
            set --function cmd rubocop --enable-pending-cops --lint --autocorrect
            if $read_from_file
                set --append cmd "$file"
            else
                set --append cmd --stderr --stdin tmp.rb
            end
        case '*'
            echo "fix: no fixer available for $extension files" >&2
            return 2
    end

    $cmd
end
