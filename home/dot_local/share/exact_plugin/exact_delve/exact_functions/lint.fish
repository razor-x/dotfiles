function lint \
    --description 'Lint a file or stdin with an appropriate code linter'

    argparse 'e/extension=' -- $argv
    or return

    set --function arg_count (count $argv)

    if test "$arg_count" -eq 0
        set --function use_stdin true
    else
        set --function use_stdin false
    end

    if "$use_stdin"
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
        echo 'usage: lint [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if "$use_stdin"; and isatty stdin
        echo 'usage: lint [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if "$use_stdin"; and not set --query --function extension
        echo 'usage: COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "lint: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "lint: cannot lint files missing a file extension: $file" >&2
        echo "use 'lint -e EXT FILE' to lint this file" >&2
        return 1
    end

    # ShellCheck uses the .bash suffix to infer Bash when there is no shebang.
    set --function tmp_extensions \
        .bash \
        .go

    if "$use_stdin"; and contains "$extension" $tmp_extensions
        set --function use_tmp_file true
    else
        set --function use_tmp_file false
    end

    if "$use_tmp_file"
        set --function tmp_file (mktemp --suffix "$extension")
        or return
        set --function file "$tmp_file"
        cat >"$file"
        or begin
            set --function result "$status"
            rm -- "$tmp_file"
            return "$result"
        end
    end

    switch "$extension"
        case .bash .sh .zsh
            set --function cmd shellcheck
            if "$read_from_file"; or "$use_tmp_file"
                set --append cmd "$file"
            else
                set --append cmd -
            end
        case .clj
            set --function cmd clj-kondo --lint
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd -
            end
        case .fish
            set --function cmd fish --no-execute
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .go
            set --function cmd golangci-lint run "$file"
        case .js .jsx .ts .tsx .json .jsonc .css .graphql
            set --function cmd biome lint
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd --stdin-file-path="tmp.$extension"
            end
        case .lua
            set --function cmd selene
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd -
            end
        case .php
            set --function cmd mago lint
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd --stdin-input /dev/stdin
            end
        case .py
            set --function cmd ruff check
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd --stdin-filename tmp.py -
            end
        case .rb
            set --function cmd rubocop --enable-pending-cops --lint
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd --stdin tmp.rb
            end
        case '*'
            echo "lint: no linter available for $extension files" >&2
            return 2
    end

    if "$use_tmp_file"
        $cmd
        set --function result "$status"
        rm -- "$tmp_file"
        return "$result"
    end

    $cmd
end
