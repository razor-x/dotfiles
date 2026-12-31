# TODO

## Shell and development

- [ ] `devel` - GitHub stars
- [ ] `tui.fish`
- [ ] `broot`
- [ ] `man dotfiles`
- [ ] Find tools under `home/` that `just check-config` doesn't cover yet.
      Add their native configuration checks where available.

## GPG

- [ ] Give each host its own GPG signing subkey, as with SSH keys.
      Keep the primary secret key offline and install only the host's own signing subkey
      and the encryption subkey it needs for `pass`.
      Update the bootstrap instructions to transfer the subkey without writing
      the exported key to a temporary file on either machine.
      Verify that GitHub recognizes commits signed on each host and that a lost
      host's subkey can be revoked without replacing the others.

## Arch package migration

Review `../archrc-rxrc/archutil.yml` in batches against `../archrc/config/`.
Preserve the package membership of each original install set.
Track retained packages in `next-*`.
The old install command selects `main user gui`, not `next`,
so a package can belong to both sets.
Move a package to `legacy-*` only after verifying its replacement or deciding
its functionality is no longer needed.

- [x] Configure Mango to hide the idle cursor after five seconds like `unclutter`.
- [x] Enable Num Lock by default in Mango and on `tty1` through `tty6`.
- [x] Replace Redshift with Gammastep and start its tray indicator with Mango.
- [ ] Verify that the Gammastep indicator appears in Waybar and that GeoClue
      and Wayland color adjustment work in a live session.
- [x] Replace `xbindkeys`, `xautomation`, and `acpilight` with Mango bindings,
      `wtype`, and `brightnessctl`.
- [x] Review the `graphical` group.
- [ ] Decide whether to install Calibre, GIMP, and Inkscape.
- [x] Select the desktop fonts and keep `ttf-ms-win11` as a manual install.
- [ ] Add `just install-ttf-ms-win11 <hostname>` in `../archrc/`.
      Fetch the package over SSH from `$XDG_DATA_HOME/archrc/packages/` on the
      specified host and install or update it locally.
      Document this required step for graphical hosts after setting up SSH access.
- [x] Terminal and development: review `tools`, `terminal`, `neovim`, `devel`,
      and `development`.
- [x] Keep `lvm2`, add `cryptsetup`, and retire `smbclient` and `sshfs`.
- [x] Install `bluez` and `bluez-utils` and enable `bluetooth.service` when a
      Bluetooth controller is detected.
- [ ] System and hardware: review power, firmware, graphics, and host-specific packages.
- [x] Keep TeX Live and Biber, enable CUPS socket activation, and retire KindleGen.
- [x] Use browser PDF export and retire `cups-pdf` and `hplip`.
- [x] Retire Nginx, Samba, and Mathematica.
- [x] Keep `python-yaml` through `podman-compose` and `util-linux` through `base`.

## Application configuration

Review each application's defaults separately from package selection.
As each batch adds applications, list any setup still worth reviewing here.

### Terminal and development

- [ ] Make the Fish package abbreviations and fuzzy install and remove commands
      work with Paru on new hosts and Aura on legacy hosts.
- [ ] Manage Git LFS filters in the global Git configuration.
      Test a fresh checkout and a push against a local LFS remote.
- [ ] Verify rootless Podman and Docker compatibility on a new host.

### Desktop

- [ ] Choose the default desktop fonts and configure Fontconfig fallbacks.
- [ ] Review Fuzzel's appearance, keyboard navigation, and terminal launches.
- [ ] Review Mako's notification styling, timeouts, and actions.
- [ ] Review Waybar's modules, styling, and behavior on multiple monitors.
- [ ] Check Mango's XDG portal routing for Darkman, GTK, and wlroots.
      Test automatic theme changes, file selection, and screen sharing.
- [ ] Test Flameshot under Wayland, including region selection and clipboard copies.
- [ ] Check whether Foot needs any configuration as a fallback terminal.

### Applications

- [ ] Decide whether Transmission downloads should continue after logout.
      Compare the old `transmission-gtk --minimized` user unit with the system
      `transmission-daemon.service` from `transmission-cli`.
      Review download directories, file ownership, magnet links, and `.torrent` files.
- [ ] Review KeePassXC database access, auto-lock, and browser integration.
- [ ] Review Firefox and Firefox Developer Edition profiles and browser defaults.
- [ ] Review Helium's profile and verify its web app scratchpads before retiring `google-chrome`.
- [ ] Check Neovide's font, scaling, and launch from Yazi.
- [ ] Review Foliate's reading preferences and EPUB association.
- [ ] Review Zathura's theme, clipboard behavior, and document associations.
      Test CBZ and CBR files before retiring `mcomix`.
- [ ] Review Swayimg's navigation and image associations before retiring `viewnior`.
- [ ] Review mpv's playback settings and hardware decoding.
      Make mpv the default video player.
      Preserve the browser defaults in `../dotfiles-rxrc/config/mimeapps.list`.
- [ ] Test VLC as a backup player and check which codecs and output plugins it needs.
- [ ] Install Insync when configuring Google Drive synchronization.
      Review folder selection and whether to start it as a systemd user service.

## Arch boot configuration and recovery

Keep hostname rules and shared boot templates in `../archrc/`.
Store each host's boot files outside Git under `$XDG_DATA_HOME/archrc/`
(default `~/.local/share/archrc/`), alongside `packages/`.

- [ ] Have `bootstrap.sh` copy the provisioned `fstab` to `current/fstab` and
      generate `current/arch.conf` from the shared template and root UUID.
      Migrate existing hosts before removing their boot files from Git.
- [ ] Configure aconfmgr to deploy `/etc/fstab` and `/boot/loader/entries/arch.conf`
      exclusively from `current/` on every `just apply`.
      Fail if either file is missing instead of regenerating it or using a checkpoint.
      Leave `checkpoints/` untouched.
- [ ] Add `just checkpoint-boot` to copy both files from `current/` into
      `checkpoints/<timestamp>/` after manually verifying a successful boot.
      Keep older checkpoints until explicitly deleted.
- [ ] Add `just boot-checkpoints` to list available timestamps.
- [ ] Add `just rollback-boot [timestamp]` to restore the selected checkpoint
      to both `current/` and the installed system without a full `just apply`.
      Default to the latest checkpoint.
- [ ] Document and test offline recovery from the Arch ISO with `arch-chroot`.
      Mount the root, home, and EFI filesystems as needed and use the installed
      user's checkpoints rather than root's data directory.

## Physical hardware

Configure each physical host when it is available for testing.
Keep drivers and system power settings in `../archrc/` and Mango settings and keybindings here.

- [ ] Configure LVM and LUKS in `../archrc/` for physical hosts.
      Verify early boot unlocking and Num Lock at the passphrase prompt.
- [ ] Test driverless printing with CUPS when a printer is available.
- [ ] Configure the GPU drivers for each host.
- [ ] Set up monitor profiles for the built-in display and external monitors.
- [ ] Check which inputs and outputs PipeWire and WirePlumber select at login
      and after reconnecting a headset.
- [ ] Test both brightness keys and `Super+F4` to disable and re-enable the touchpad.
- [ ] Verify that each mouse wheel tilt switches exactly one tab with and without
      the mouse's onboard shortcuts enabled.
- [ ] Decide what closing the lid should do with and without an external monitor.
- [ ] Configure suspend and verify that the session stays locked after resume.

## Sandbox credentials

- [ ] Revisit credential access in nono now that the more urgent filesystem
      restrictions are in place.
      Audit which long-lived credentials Pi can extract from the environment,
      files, agent sockets, and Secret Service, not just which it can use.
- [ ] Let Pi perform authorized operations without exposing long-lived credentials.
      Check nono's credential injection and network proxy support first.
      Prefer agent sockets for signing and short-lived, scoped tokens for APIs.
      For tools that need `pass`, evaluate running the tool outside the sandbox
      behind a restricted interface or having a proxy authenticate approved requests.
      Verify that Pi can complete each task without retrieving the underlying secret.

## Desktop secrets

- [ ] Replace GNOME Keyring's Secret Service with `pass` and `pass-secret-service-bin`
      to store each secret in a separate encrypted file and reuse `gpg-agent`.
      Verify that Helium can store and retrieve credentials before switching.
- [ ] Have `load_private_keys.fish` prompt once for the passphrase shared by the
      separate GPG signing and encryption subkeys.
      Use `gpg-preset-passphrase` to cache it for both subkeys in `gpg-agent`.
      Store the SSH key passphrase in `pass` and supply it to `ssh-add` via `SSH_ASKPASS`.
      Verify that signing, SSH authentication, and Secret Service access work
      without another prompt while the keys are cached.
- [ ] Once the new Secret Service works, grant direct access only to nono profiles
      trusted to read the credentials it returns.
      Keep Pi on the restricted interfaces above.
      Check Firefox, Chrome, and GitHub CLI for settings that bypass the keyring.
      Remove those settings where supported, including `--insecure-storage` from
      the `gh auth login` instructions in `README.md`.
      Verify that `gh` stores its token in the keyring rather than in plaintext.

## Mango

- [ ] Retire `env-exec` and its man page only after the X11 setup stops using it.
      Verify that apps launched from Mango and Fuzzel with `uwsm app -t service`
      pick up `environment.d` changes after `systemctl --user daemon-reload`
      without restarting Mango, and that new windows still get focus.
- [ ] Define an array of wallpaper mappings in chezmoi YAML.
      Each entry maps a host, monitor, and orientation to one or more directories.
      Allow monitors to share directories, as on Frigg.
      Silently skip missing directories and search the remaining ones.
      Fall back to `default.png` if no mapping matches or no usable images are found.
- [x] Choose Swayimg's thumbnail gallery as the wallpaper picker.
- [ ] Bind `Super+B` to select a random wallpaper and `Super+Shift+B` to open the picker.
      In the gallery, use HJKL to navigate, Enter to select, and Escape to cancel.
      Both shortcuts search the directories for the focused monitor's current orientation
      and change only that monitor.
- [ ] Remember the last selection separately for each monitor and orientation.
      Restore it at login and when a monitor reconnects or rotates.
      Fall back to `default.png` if there is no saved selection or it cannot be restored.
      Do not rotate wallpapers automatically.
- [ ] Have Swaylock show each monitor's current wallpaper when the screen locks.
      Use the same selection as swaybg for that monitor and orientation.
      Fall back to `default.png` if the image is unavailable.
- [ ] Bind `Super+T` to toggle light and dark mode with `darkman toggle`.
- [ ] Bind `Super+Shift+T` to toggle Gammastep's color temperature adjustment with `SIGUSR1`.
- [ ] Bind `Super+Shift+Space` to cycle layouts in reverse.
- [ ] Bind `Print` to save a full-screen PNG to `~/drive/screenshots/<hostname>/`
      with a timestamped filename.
      Show the filename in a notification on success and report capture failures.
- [x] Bind the brightness keys, `Super+F4` for the touchpad, and mouse wheel tilt for tabs.
- [ ] Bind the media keys for volume and playback.
- [ ] Recreate Awesome's dropdowns as named scratchpads using Helium's `--app` mode.
      Each shortcut should launch the app or toggle its existing window.
      Keep it above tiled windows, filling the work area and visible across tags.
  - `Super+E` - Discord
  - `Super+D` - Slack
  - `Super+I` - Gmail
  - `Super+S` - YouTube Music

## Chezmoi source paths

- [ ] Find a way to remove stale files without making Pi and Neovim tooling translate `exact_` paths.
      Chezmoi only removes unmanaged entries directly inside an `exact_` directory.
      In a test, `exact_local/src/` retained a deleted `continue.ts`,
      but `exact_local/exact_src/` removed it.
  - Pi: renaming `src/` and `src/lib/` would break relative TypeScript imports because chezmoi strips the prefixes on install.
    Compare two ways to clean up even temporary files deployed during development and never committed:
    - Template `home/.chezmoiremove` to list installed `src/**/*.ts` files missing from the source tree.
      An isolated test removed stale files in both directories and left managed files unchanged.
      A second apply made no changes.
    - Use a `run_before_` script to delete the installed extension's `src/` before each apply.
      This rewrites unchanged files and risks leaving the extension broken if the apply fails.
  - Neovim: `nvimrc.sh` strips the prefixes for standalone installs,
    while `tests/subs.lua` and `picker.lua` hardcode prefixed source paths under `home/dot_config/exact_nvim/`.
  - Evaluate replacing the custom sync logic in `pi-sync-dotfiles` with a scoped `chezmoi apply`.
    Verify that sync removes stale extension files without deleting dependency files.
    In an isolated test, the current cleanup deleted `node_modules/demo/index.d.ts`,
    but the copy step skipped `node_modules` and never restored it.
    Copying skills verbatim preserves the unwanted prefixes.
    Nono blocks chezmoi's default state database, but applying `AGENTS.md`, local extensions,
    and local skills to a temporary destination worked with `--config /dev/null --config-format yaml`,
    a temporary `--persistent-state` file, and `--exclude scripts,externals`.

## Pi instructions

- [ ] If template exclusions become hard to maintain, add a chezmoi option
      to omit machine-specific conventions when rendering shared instructions.
      Keep them enabled by default.

## Pi skills

- [ ] Verify that Pi and its plugins still discover and load all 17 local skills after the `exact_` renames.
      In isolation, both `chezmoi apply` and the updated `pi-sync-dotfiles` preserved the installed paths.
      Check for plugins that read source directories directly or expect directory names to match skill names.
      Test `/skill:` completion and invocation after a fresh start and a live reload.
- [ ] `/skill:pr-split` - Compare reference skills for splitting a branch into reviewable PRs and verifying each one.
- [ ] `/skill:pr-finish` - Clean up the working tree, validate changes, and prepare commits and a PR.
- [ ] `/skill:repo-propagate` - Find and apply equivalent changes across repos.
