#!/usr/bin/env fish

if type --query VBoxManage
    VBoxManage setproperty machinefolder "$HOME/virtualboxes"
else
    echo 'Cannot configure VirtualBox: VBoxManage not found.' >&2
    return 1
end
