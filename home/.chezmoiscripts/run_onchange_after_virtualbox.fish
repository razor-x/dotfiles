#!/usr/bin/env fish

if type --query VBoxManage
    set --local machinefolder "$HOME/virtualboxes"
    VBoxManage setproperty machinefolder $machinefolder
    mkdir --parents $machinefolder
    mkdir --parents "$machinefolder/media"
else
    echo 'Cannot configure VirtualBox: VBoxManage not found.' >&2
    return 1
end
