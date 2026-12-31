function set-location \
    --description 'Set the system time zone and GeoClue location by city'

    if test (count $argv) -ne 0
        printf 'Usage: set-location\n' >&2
        return 2
    end

    if test -n "$XDG_DATA_HOME"
        set --function data_home "$XDG_DATA_HOME/geonames"
    else
        set --function data_home "$HOME/.local/share/geonames"
    end

    set --function cities "$data_home/cities5000.tsv"
    if not test -s "$cities"
        mkdir --parents -- "$data_home"; or return
        set --function tmp (mktemp "$cities.XXXXXX"); or return
        set --function url \
            https://download.geonames.org/export/dump/cities5000.zip
        printf 'Downloading cities from GeoNames...\n' >&2
        curl --fail --silent --show-error --location "$url" \
            | bsdtar --extract --to-stdout --file - cities5000.txt \
            | awk --field-separator '\t' '
                NF == 19 && $18 {
                    city = $2 ", " $11 ", " $9
                    altitude = $16 != "" ? $16 : $17
                    print city "\t" $18 "\t" $5 "\t" $6 "\t" altitude
                }
            ' >"$tmp"
        if string match --quiet --invert 0 $pipestatus; or not test -s "$tmp"
            rm --force -- "$tmp"
            printf 'Could not load the GeoNames city list.\n' >&2
            return 1
        end
        mv -- "$tmp" "$cities"; or return
    end

    fzf --prompt='City: ' --no-multi --delimiter=\t --with-nth=1,2 <"$cities" \
        | read --function --delimiter \t city timezone lat lon altitude
    string match --quiet --invert 0 $pipestatus; and return 1
    confirm_action "Set location to $city and time zone to $timezone?" y
    or return

    if not getent group geoclue >/dev/null
        printf 'Install GeoClue before setting the system location.\n' >&2
        return 1
    end

    set --function previous (timedatectl show --property=Timezone --value)
    or return
    sudo timedatectl set-timezone -- "$timezone"; or return

    set --function city_accuracy 15000
    printf '%s\n' "$lat" "$lon" "$altitude" "$city_accuracy" \
        | sudo install --group=geoclue --mode=0640 /dev/stdin /etc/geolocation
    or begin
        if sudo timedatectl set-timezone -- "$previous"
            printf 'Location update failed. The time zone is unchanged.\n' >&2
        else
            printf 'Location update failed. Could not restore time zone %s.\n' \
                "$previous" >&2
        end
        return 1
    end
end
