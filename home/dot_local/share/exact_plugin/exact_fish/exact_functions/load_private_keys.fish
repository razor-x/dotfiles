function load_private_keys \
    --description 'Load SSH keys into the ssh-agent and GPG keys into the GPG agent'

    set --function ssh_status 0
    if not ssh-add -l &>/dev/null
        ssh-add
        set ssh_status $status
    else
        echo 'SSH keys already loaded.'
    end

    if not gpg-connect-agent 'keyinfo --list' /bye 2>/dev/null \
            | string match --regex --quiet '1 P'
        echo '' | gpg --clearsign --armor &>/dev/null
        or return "$status"
    else
        echo 'GPG keys already loaded.'
    end
    return "$ssh_status"
end
