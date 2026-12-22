#!/usr/bin/env fish

set --local plugins home/dot_config/fish/fish_plugins
set --local contents (string collect <"$plugins")
or exit 1
set --local updated

for plugin in (string split \n -- "$contents")
    if string match --quiet --regex '^(?<repo>[^/@]+/[^/@]+)@[[:xdigit:]]{40}$' -- "$plugin"
        set --local releases (gh api "repos/$repo/releases" --paginate --slurp)
        or exit 1
        set --local ref (printf '%s\n' "$releases" | jq --raw-output \
            'add | map(select(.draft == false and .prerelease == false)) | max_by(.published_at) | .tag_name // empty')
        or exit 1

        if test -z "$ref"
            set ref (gh api "repos/$repo" --jq .default_branch)
            or exit 1
        end

        set --local commit (gh api --method GET "repos/$repo/commits" \
            --raw-field "sha=$ref" --raw-field per_page=1 --jq '.[0].sha')
        or exit 1

        if not string match --quiet --regex '^[[:xdigit:]]{40}$' -- "$commit"
            printf 'Invalid commit for %s: %s\n' "$repo" "$commit" >&2
            exit 1
        end

        set --append updated "$repo@$commit"
        printf 'resolved %s@%s to %s\n' "$repo" "$ref" "$commit"
    else
        set --append updated "$plugin"
    end
end

printf '%s\n' $updated >"$plugins"
