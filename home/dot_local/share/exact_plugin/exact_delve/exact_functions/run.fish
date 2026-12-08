function run \
    --description 'Run a file or stdin with an appropriate interpreter'

    argparse --ignore-unknown 'e/extension=' -- $argv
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

    if test "$arg_count" -eq 0
        set --function script_args
    else
        set --function file "$argv[1]"
        set --function script_args $argv[2..-1]
    end

    if "$use_stdin"; and isatty stdin
        echo 'usage: run [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | run (-e | --extension) EXT' >&2
        return 1
    end

    if "$use_stdin"; and not set --query --function extension
        echo 'usage: COMMAND | run (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -ge 1
        if not test -f "$file"
            echo "run: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "run: cannot run files missing a file extension: $file" >&2
        echo "use 'run -e EXT FILE' to run this file" >&2
        return 1
    end

    set --function tmp_extensions \
        .c \
        .go

    if "$use_stdin"; and contains "$extension" $tmp_extensions
        set --function use_tmp_file true
    else
        set --function use_tmp_file false
    end

    if "$use_tmp_file"
        set --function tmp_dir (mktemp --directory)
        or return
        set --function file "$tmp_dir/stdin$extension"
    end

    set --function compile_cmd true
    switch "$extension"
        case .bash .sh
            set --function cmd bash
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .zsh
            set --function cmd zsh
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .c
            set --function output (path change-extension '' "$file")
            if not string match --quiet '*/*' "$output"
                set output "./$output"
            end
            set compile_cmd clang -o "$output" "$file"
            set --function cmd "$output"
        case .fish
            set --function cmd fish
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .go
            set --function cmd go run "$file"
        case .js .jsx .ts .tsx
            set --function cmd bun run
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd -
            end
        case .lua
            set --function cmd lua
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .php
            set --function cmd php
            if "$read_from_file"
                set --append cmd "$file"
            end
        case .py
            set --function cmd python
            if "$read_from_file"
                set --append cmd "$file"
            else
                set --append cmd -
            end
        case .rb
            set --function cmd ruby
            if "$read_from_file"
                set --append cmd "$file"
            end
        case '*'
            echo "run: no runner available for $extension files" >&2
            return 2
    end

    if "$use_tmp_file"
        cat >"$file"; and $compile_cmd; and $cmd $script_args
        set --function result "$status"
        rm --recursive -- "$tmp_dir"
        return "$result"
    end

    $compile_cmd; and $cmd $script_args
end
