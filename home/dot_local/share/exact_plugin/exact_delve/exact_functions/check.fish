function check \
    --description 'Check a file or supported stdin with an appropriate static analyzer'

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
        echo 'usage: check [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and isatty stdin
        echo 'usage: check [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and not set --query --function extension
        echo 'usage: COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "check: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "check: cannot check files missing a file extension: $file" >&2
        echo "use 'check -e EXT FILE' to check this file" >&2
        return 1
    end

    set --function stdin_extensions \
        .php

    if $use_stdin; and not contains "$extension" $stdin_extensions
        echo "check: checking $extension files requires a filename" >&2
        return 2
    end

    switch "$extension"
        case .c
            set --function cmd clang-check "$file"
        case .go
            set --function cmd go vet "$file"
        case .php
            set --function cmd mago analyse
            if $read_from_file
                set --append cmd "$file"
            else
                set --append cmd --stdin-input /dev/stdin
            end
        case .py
            set --function cmd pyright "$file"
        case .ts .tsx
            set --function cmd tsc --noEmit
            if test "$extension" = .tsx
                set --append cmd --jsx react-jsx --skipLibCheck
            end
            set --append cmd "$file"
        case '*'
            echo "check: no checker available for $extension files" >&2
            return 2
    end

    $cmd
end
