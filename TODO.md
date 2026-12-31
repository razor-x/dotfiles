# TODO

## Wayland desktop

Mango is the primary compositor and Sway is the fallback.
Keep packages, PAM, and system services in `../archrc/`.
Keep application settings, keybindings, and systemd user services here.
The X11 setup in `../archrc-rxrc/` and `../dotfiles-rxrc/` still runs on other hosts.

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

## Shell and development

- [ ] Find tools under `home/` that `just check-config` doesn't cover yet.
      Add their native configuration checks to `tools/check_configs.fish` where available.
- [ ] Check the first chezmoi apply with no existing `environment.d` files.
      In an isolated render, `home/.chezmoitemplates/user_env_hash` returned an
      empty value and the systemd environment generator rejected `USER_ENV_HASH`.
      Verify the first and second applies before changing the hash logic.

### Needs clarification

- [ ] Clarify what `devel` should do with GitHub stars.
- [ ] Identify which `tui.fish` changes are still wanted beyond Paru support.
- [ ] Clarify what remains for `broot` beyond the existing `br` function and
      `run_onchange_after_broot.fish.tmpl`.
- [ ] Identify what `man dotfiles` should cover beyond the section generated from `README.md`.

## GPG

- [ ] Give each host its own GPG signing subkey, as with SSH keys.
      Keep the primary secret key offline and install only the host's own signing subkey
      and the encryption subkey it needs for `pass`.
      Update the bootstrap instructions to transfer the subkey without writing
      the exported key to a temporary file on either machine.
      Verify that GitHub recognizes commits signed on each host and that a lost
      host's subkey can be revoked without replacing the others.

## Arch package migration

Review the remaining packages in `../archrc-rxrc/archutil.yml` in batches.
Agree on each batch before editing either repo.
Declare direct requirements in `../archrc/config/` and track retained packages
in `next-*`, including those installed through dependencies.
Move a package to `legacy-*` only after verifying its replacement or deciding
its functionality is no longer needed.

The old install command selects `main user gui`, not `next`.
Share categories between sets rather than moving packages out of the original sets.
Compare each of the nine original sets against `97dadb2:archutil.yml` in `../archrc-rxrc/`.
Check all package name counts against the pre-edit file, including both `mesa` entries.
Only `next` membership should change.

### Deferred decisions

- [ ] Decide whether to install Calibre, GIMP, and Inkscape.
- [ ] Review `google-chrome`, `mcomix`, and `viewnior` after the replacement
      tests in [GUI applications](#gui-applications).
- [ ] Review the remaining system packages during [physical hardware](#physical-hardware) setup.

## Application configuration

Use `home/.chezmoiignore` to gate each GUI application's config independently.
Install user unit definitions and drop-ins unconditionally and manage enablement
in `home/.chezmoidata/systemd.yaml`.

### Terminal and development

- [ ] Support Paru on new hosts without breaking Aura on legacy hosts.
      Check the abbreviations in `tui.fish` and the commands and previews in
      `arch_package_fzf_install.fish` and `arch_package_fzf_remove.fish`.
      Test each helper independently, including cancellation without a transaction.
- [ ] Manage Git LFS filters in the global Git configuration.
      Test a fresh checkout and a push against a local LFS remote.
- [ ] Verify rootless Podman, Compose, and Docker clients on a new host.
      Check subordinate UID and GID ranges and access to the existing user `podman.socket`.

### Desktop

- [ ] Add `just install-ttf-ms-win11 <hostname>` in `../archrc/`.
      Fetch the prebuilt package over SSH from `$XDG_DATA_HOME/archrc/packages/`
      on the specified host, verify its checksum, and install or update it locally.
      Document this required step for graphical hosts after SSH setup, not during provisioning.
      Keep the package excluded from aconfmgr and Paru updates.
- [ ] Choose desktop fonts and Fontconfig fallbacks that also work before the
      manual Windows font install.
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
      `../dotfiles-rxrc/manifest.js` installs `../dotfiles-rxrc/config/mimeapps.list`.
      Preserve the Firefox HTTP and HTTPS handlers and avoid competing writes.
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
- [ ] Review mpv's playback settings and hardware decoding.
      Make mpv the default video player once MIME ownership is settled.
- [ ] Test VLC as a backup player and check which codecs and output plugins it needs.
- [ ] Install Insync when configuring Google Drive synchronization.
      Review folder selection and whether to start it as a systemd user service.

## Arch boot configuration and recovery

Keep hostname rules and shared boot templates in `../archrc/`.
`config/20-system.sh` currently expects files named for the running host.
On `gungnir`, `just check-config` stops because `config/files/etc/fstab.gungnir` is missing.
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
      Local checkpoints cover configuration mistakes, not disk failure.
- [ ] Before retiring `../archrc-private/`, verify that no legacy installs still
      need it via `../archrc-rxrc/manifest.js` and `package.json`.
      Keep WireGuard configuration private and separate from boot provisioning.

## Physical hardware

Configure each physical host when it is available for testing.
Keep drivers and system power settings in `../archrc/` and Mango settings and keybindings here.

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
- [ ] Check which inputs and outputs PipeWire and WirePlumber select at login
      and after reconnecting a headset.
- [ ] Test both brightness keys and `Super+F4` to disable and re-enable the touchpad.
- [ ] Verify that each mouse wheel tilt switches exactly one tab with and without
      the mouse's onboard shortcuts enabled.
- [ ] Decide what closing the lid should do with and without an external monitor.
- [ ] Configure suspend and verify that the session stays locked after resume.

### CPU and graphics (last)

- [ ] Select `intel-ucode` or `amd-ucode` for each physical CPU and verify early loading.
      Leave microcode updates to the host in VMs.
- [ ] Check whether to declare `mesa` explicitly rather than relying on GUI dependencies.
      Preserve both legacy declarations in the `bumblebee` and `vmware` categories or
      their migrated equivalents.
- [ ] Choose `intel-media-driver` or `libva-intel-driver` by Intel GPU generation.
      Verify hardware video decoding on the target device.
- [ ] Check GPU support before selecting `nvidia-open` and `nvidia-utils`.
      Verify Mango startup and external outputs on the target host.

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

Edit `home/dot_config/exact_mango/config.toml.tmpl` for Mango bindings.
Use `uwsm app -t service --` for application launches.

- [ ] Verify that new apps launched through UWSM from Mango and Fuzzel pick up
      `environment.d` changes without restarting Mango or existing services.
      Check that `home/.chezmoiscripts/run_onchange_after_units.fish.tmpl` runs
      `systemctl --user daemon-reload` once per change.
- [ ] Retire `env-exec` and its man page only after `../awesome-copycats/rc.lua.template`
      stops calling it on X11.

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
      Allow monitors to share directories, as on Frigg.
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
      Use the URLs in `../awesome-copycats/rc.lua.template` and the Wiremix rule
      as a reference for Mango's named scratchpads.
      Check each app's actual Wayland app ID or title before writing its rule.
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
