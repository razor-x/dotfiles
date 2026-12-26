#!/usr/bin/env fish

if type --query gpgconf
    set --local gpg_home (gpgconf --list-dirs homedir)
    or return 1
    mkdir --parents --mode=0700 "$gpg_home"
else
    echo 'Cannot create GnuPG home: gpgconf not found.' >&2
    return 1
end
