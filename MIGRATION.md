# Migration

## Wayland desktop

Mango is the primary compositor and Sway is the fallback.
Keep packages, PAM, and system services in `../archrc/`.
Keep application settings, keybindings, and systemd user services here.
Keep the X11 setup working on hosts that haven't migrated yet.

For work without a live desktop, start with [Mango shortcuts](#shortcuts) or
[terminal and development](#terminal-and-development).

### VM display

Open `anny` with `just vm anny` in `../archrc/` using the same user's libvirt session.
Keep VirGL acceleration enabled.
Set View > Scale Display > Never in virt-manager to avoid blurry text.

- [ ] Enable guest auto-resize in virt-manager and check whether the resolution follows
      the window size.
      Run `wlr-randr | rg 'current|preferred'` inside the guest before and after resizing.
      The SPICE agent channel was connected, but wlroots support is unverified.
- [ ] Once the host's `virglrenderer` includes
      [the cursor fix](https://gitlab.freedesktop.org/virgl/virglrenderer/-/merge_requests/1611),
      test a fresh guest session without `WLR_NO_HARDWARE_CURSORS`.
      The workaround fixes the inverted cursor but leaves two cursors.
      Remove it from `../archrc/config/21-virtualization.sh` only after the test passes.
      Expect one upright cursor aligned with the click target.

## Arch packages and services

Agree on each package batch before editing either repo.
Declare direct requirements in `../archrc/config/` and leave the X11 package sets unchanged.
Retire a package only after verifying its replacement or deciding it is no longer needed.

### Packages

- [ ] Decide whether to install Calibre, GIMP, and Inkscape.
- [ ] Review `google-chrome`, `mcomix`, and `viewnior` after the replacement
      tests in [GUI applications](#gui-applications).
- [ ] Review the remaining system packages during [physical hardware](#physical-hardware) setup.

### System services

- [ ] Decide whether to enable `fstrim.timer` for periodic TRIM.
      Verify that the target storage supports discard.
- [ ] Decide whether to keep `Storage=none` in `coredump.conf` to prevent
      persistent storage of core dumps.

### Networking

- [ ] Test Wi-Fi on first boot and after suspend.
      Verify that iwd reconnects and systemd-networkd obtains an address and DNS servers.
      The old setup let iwd configure the network itself.
- [ ] Decide whether to keep `DNSOverTLS=opportunistic` and `DNSSEC=off` in systemd-resolved.
      Check that DNS still works after resume without restarting the resolver.
- [ ] Decide which hosts need Tailscale.
      Install `tailscale` and enable `tailscaled.service` on those hosts.
      Verify split DNS through the systemd-resolved stub with both tailnet and public names.

## Application configuration

Use `home/.chezmoiignore` to gate each GUI application's config independently.
Install user unit definitions and drop-ins unconditionally and manage enablement
in `home/.chezmoidata/systemd.yaml`.

### Terminal and development

- [ ] Support Paru on new hosts without breaking Aura on legacy hosts.
      Check the abbreviations in `smol.fish` and the commands and previews in
      `arch_package_fzf_install.fish` and `arch_package_fzf_remove.fish`.
      Test each helper independently, including cancellation without a transaction.
- [ ] Manage Git LFS filters in the global Git configuration.
      Test a fresh checkout and a push against a local LFS remote.
- [ ] Verify rootless Podman, Compose, and Docker clients on a new host.
      Check subordinate UID and GID ranges and access to the existing user `podman.socket`.
      Decide whether unqualified image names should still resolve to `docker.io`
      or whether to require fully qualified names.

### Desktop

- [ ] Build `ttf-ms-win11` once and keep the package in `$XDG_DATA_HOME/archrc/packages/`
      on the source host.
      No private package repository is needed.
- [ ] Decide where the destination host gets a trusted checksum or signing key.
- [ ] Add `just install-ttf-ms-win11 <hostname>` in `../archrc/`.
      Run it on the destination to fetch the package over SSH from the specified host,
      verify it, and install or update it locally.
      Document this required step for graphical hosts after SSH setup, not during bootstrap.
      Keep the package excluded from aconfmgr and Paru updates.
- [ ] Choose desktop fonts and Fontconfig fallbacks that also work before the
      manual Windows font install.
- [ ] Decide whether to keep `~/.config/user-dirs.dirs` pointing downloads to
      `~/downloads` and all other XDG user directories to `$HOME`.
      Check the browser and file picker on a fresh login.
- [ ] Choose a GTK theme, icons, font, and font rendering settings.
      Check that GTK applications follow Darkman in both light and dark mode.
- [ ] Review Fuzzel's appearance and keyboard navigation.
      Launch a `Terminal=true` desktop entry with `Super+R` and verify that
      `home/dot_config/exact_fuzzel/fuzzel.ini` runs it in Kitty through UWSM.
- [ ] Review Mako's notification styling, timeouts, and actions.
- [ ] Review Waybar's modules, styling, and behavior on multiple monitors.
- [ ] Configure Mango's XDG portal routing: Darkman for Settings, GTK for file
      selection, and wlroots for screenshots and screen sharing.
      Verify the reported color scheme after `darkman toggle`, open a file picker,
      and share a screen from a browser.
- [ ] Test `Super+C` in Mango after configuring the portals.
      Select a region in Flameshot and paste the image into another application.
- [ ] Check whether Foot needs any configuration as a fallback terminal.

### GUI applications

- [ ] Decide which installer owns `~/.config/mimeapps.list` before changing defaults.
      The X11 installer writes `firefox.desktop` for both `x-scheme-handler/http`
      and `x-scheme-handler/https`.
      Preserve both handlers and avoid competing writes.
- [ ] Decide whether Transmission downloads should continue after logout.
      Compare the old `transmission-gtk --minimized` user unit with the system
      `transmission-daemon.service` from `transmission-cli`.
      Review download directories, file ownership, magnet links, and `.torrent` files.
- [ ] Review KeePassXC database access, auto-lock, and browser integration.
- [ ] Review Firefox and Firefox Developer Edition profiles and browser defaults.
- [ ] Review Helium's profile and test the [web app scratchpads](#web-app-scratchpads)
      before retiring `google-chrome`.
- [ ] Check Neovide's font, scaling, and launch from Yazi.
- [ ] Review Foliate's reading preferences and EPUB association.
- [ ] Review Zathura's theme, clipboard behavior, and document associations.
      Test CBZ and CBR files before retiring `mcomix`.
- [ ] Test Swayimg as a standalone viewer, including navigation and opening images
      from the file manager, before retiring `viewnior`.
      `home/dot_config/exact_yazi/yazi.toml.tmpl` uses imv to open folders.
      Test opening a folder in Swayimg and copying an image or its path to the
      Wayland clipboard before retiring the imv bindings that use `xclip`.
- [ ] Review mpv's playback settings and hardware decoding.
      Make mpv the default video player once MIME ownership is settled.
- [ ] Test VLC as a backup player and check which codecs and output plugins it needs.
- [ ] Install Insync when configuring Google Drive synchronization.
      Review folder selection and whether to start it as a systemd user service.

## Arch boot configuration and recovery

Keep hostname rules and the shared loader template in `../archrc/`.
Generated boot files need neither host tags nor a private repository.
`provision.sh` generates `fstab` from the mounted target filesystems.
`config/20-system.sh` currently expects files named for the running host.
On `gungnir`, `just check-config` stops because `config/files/etc/fstab.gungnir` is missing.
Store each host's boot files outside Git under `$XDG_DATA_HOME/archrc/`
(default `~/.local/share/archrc/`), alongside `packages/`.

- [ ] Have `bootstrap.sh` copy the provisioned `fstab` to `current/fstab` and
      generate `current/arch.conf` from the shared template and root UUID.
      Verify each existing host's local copies before removing its boot files from Git.
- [ ] Configure aconfmgr to deploy `/etc/fstab` and `/boot/loader/entries/arch.conf`
      exclusively from `current/` on every `just apply`.
      Fail if either file is missing instead of regenerating it or using a checkpoint.
      Leave `checkpoints/` untouched.
- [ ] Add `just checkpoint-boot` to copy both files from `current/` into
      `checkpoints/<timestamp>/`.
      Run it manually after verifying a successful boot.
      Keep older checkpoints until explicitly deleted.
- [ ] Add `just boot-checkpoints` to list available timestamps.
- [ ] Add `just rollback-boot [timestamp]` to restore the selected checkpoint
      to both `current/` and the installed system without a full `just apply`.
      Default to the latest checkpoint.
- [ ] Document and test offline recovery from the Arch ISO with `arch-chroot`.
      Mount the root, home, and EFI filesystems as needed and use the installed
      user's checkpoints rather than root's data directory.
      Local checkpoints cover configuration mistakes, not disk failure.

## Manual setup

- [ ] Document how to install private SSH aliases manually on each host.
- [ ] Document how to install the WireGuard configuration and keys manually on the laptop.
      Keep them private and separate from boot provisioning.

## Physical hardware

Configure each physical host when it is available for testing.
Keep drivers and system power settings in `../archrc/` and Mango settings and keybindings here.

- [ ] Enable the GUI for each graphical host in `../archrc/config/00-env.sh`
      before applying the configuration.
      Only `minto` and `anny` currently set `has_gui=true`.
      Otherwise `config/50-gui.sh` disables `greetd` and skips the desktop packages.
- [ ] Review `efibootmgr` when setting up UEFI and systemd-boot.
      `../archrc/provision.sh` currently uses `bootctl install`.
- [ ] Configure LVM and LUKS in `../archrc/` for physical hosts.
      The packages are selected, but the current loader template assumes an unencrypted root.
      Verify early boot unlocking and Num Lock at the passphrase prompt.
- [ ] Test driverless printing with CUPS when a printer is available.
- [ ] Verify that a detected Bluetooth controller enables `bluetooth.service` and
      that `bluetoothctl` can pair and reconnect a device.
- [ ] Check whether the audio devices on Gungnir and Freyja still need `sof-firmware`.
- [ ] Evaluate `tlp` on a laptop after checking suspend and peripheral behavior
      on battery and AC power.
- [ ] Set up monitor profiles for the built-in display and external monitors.
      Place the portrait monitor to the left of the primary display on Freyja
      and to the right on Frigg.
      Both use clockwise rotation.
- [ ] Check which inputs and outputs PipeWire and WirePlumber select at login
      and after reconnecting a headset.
- [ ] Check Escape, Caps Lock, Ctrl, Alt, and Super on each keyboard under Wayland.
      The MateBook has a hardware database rule, but other hosts used XKB remaps.
      Avoid remapping keys twice.
- [ ] Test ZSA Oryx web flashing and live training as a regular user.
      Check whether the keyboard still needs custom udev rules or `plugdev` membership.
- [ ] Test both brightness keys and `Super+F4` to disable and re-enable the touchpad.
      Decide whether to keep Gungnir's clickfinger behavior with tap-to-click
      and horizontal scrolling disabled.
- [ ] Verify that each mouse wheel tilt switches exactly one tab with and without
      the mouse's onboard shortcuts enabled.
- [ ] Decide what closing the lid should do with and without an external monitor.
- [ ] Decide whether the power button should still suspend the system and whether
      Gungnir should suspend automatically at 5% charge or less while discharging.
- [ ] Configure suspend and verify that the session stays locked after resume.

### CPU and graphics (last)

- [ ] Select `intel-ucode` or `amd-ucode` for each physical CPU and verify early loading.
      Leave microcode updates to the host in VMs.
- [ ] Check whether to declare `mesa` explicitly rather than relying on GUI dependencies.
- [ ] Choose `intel-media-driver` or `libva-intel-driver` by Intel GPU generation.
      Verify hardware video decoding on the target device.
- [ ] Check GPU support before selecting `nvidia-open` and `nvidia-utils`.
      Verify Mango startup and external outputs on the target host.

## Mango

Edit `home/dot_config/exact_mango/config.toml.tmpl` for Mango bindings.
Use `uwsm app -t service --` for application launches.

- [ ] Verify that new apps launched through UWSM from Mango and Fuzzel pick up
      `environment.d` changes without restarting Mango or existing services.
      Check that `home/.chezmoiscripts/run_onchange_after_units.fish.tmpl` runs
      `systemctl --user daemon-reload` once per change.

### Shortcuts

- [ ] Bind the hardware volume, mute, and playback keys.
      Verify volume changes in Waybar and playback controls with an active player.
- [ ] Bind `Super+T` to `darkman toggle` and check that the Settings portal follows it.
      Decide how automatic changes should interact with the Fish `theme` command.
      Keep Darkman and Gammastep on GeoClue's static location from `set-location`.
- [ ] Bind `Super+Shift+T` to toggle Gammastep via `SIGUSR1`.
      Signal only the main process of `gammastep-indicator.service` because it
      starts Gammastep and relays the signal to it.
      Leave `gammastep.service` disabled to avoid two instances.
      Verify that a single press toggles the tray state once.
- [ ] Bind `Super+Shift+Space` to cycle layouts in reverse.
- [ ] Bind `Print` to save a full-screen PNG to `~/drive/screenshots/<hostname>/`
      with a timestamped filename.
      Show the filename in a notification on success and report capture failures.

### Wallpapers

- [ ] Define an array of wallpaper mappings in chezmoi YAML.
      Each entry maps a host, monitor, and orientation to one or more directories.
      On Frigg, both monitors share `~/wallpaper/frigg/`.
      Freyja uses `~/wallpaper/freyja/` for landscape and `~/wallpaper/freyja/vert/`
      for portrait.
      Gungnir and Mjolnir use `~/wallpaper/gungnir/`.
      Silently skip missing directories and search the remaining ones.
      Fall back to `default.png` if no mapping matches or no usable images are found.
- [ ] Bind `Super+B` to select a random wallpaper and `Super+Shift+B` to open
      Swayimg's thumbnail gallery.
      In the gallery, use HJKL to navigate, Enter to select, and Escape to cancel.
      Both shortcuts search the directories for the focused monitor's current orientation
      and change only that monitor.
- [ ] Use `swaybg` to display the last selection for each monitor and orientation.
      Restore it at login and when a monitor reconnects or rotates.
      Fall back to `default.png` if there is no saved selection or it cannot be restored.
      Do not rotate wallpapers automatically.
- [ ] Have Swaylock show each monitor's current wallpaper when the screen locks.
      Use the same selection as swaybg for that monitor and orientation.
      Fall back to `default.png` if the image is unavailable.

### Web app scratchpads

- [ ] Recreate Awesome's dropdowns as named scratchpads using `helium-browser --app`.
      Use the Wiremix rule as a reference for Mango's named scratchpads.
      Check each app's actual Wayland app ID or title before writing its rule.
      Each shortcut should launch the app or toggle its existing window.
      Keep it above tiled windows, filling the work area and visible across tags.
  - `Super+E` - [Discord](https://discord.com/app)
  - `Super+D` - Slack (use the workspace URL)
  - `Super+I` - [Gmail](https://mail.google.com)
  - `Super+S` - [YouTube Music](https://music.youtube.com)

## Final cutover

- [ ] Stop cloning `config/archrc-rxrc` through `home/.chezmoidata/repository.yaml`
      once it is no longer needed for day-to-day work.
- [ ] Decide whether to keep publishing a separate Codespaces configuration to
      `razor-x/codespaces-dotfiles`.
      If so, move the publishing workflow before archiving the old dotfiles repo.
- [ ] Retire `env-exec` and its man page only after no Awesome session uses it
      to launch Kitty or Neovide.
- [ ] After the last X11 host migrates, review the Aura helpers and the
      `xsecurelock.conf` exception in `home/.chezmoiignore` for removal.
- [ ] Before retiring `../archrc-private/`, verify that no legacy installer still
      depends on it for boot, network, Samba, or nginx configuration.
