function profile_fish_startup \
    --description 'Profiles fish shell startup time'

    set --function tmp (mktemp 'fish_profile.XXXXXX')
    or return "$status"
    fish --profile-startup "$tmp" --interactive --command exit
    and sort --numeric-sort --key=1 "$tmp"
    set --function result $status
    rm "$tmp"
    or return "$status"
    return "$result"
end
