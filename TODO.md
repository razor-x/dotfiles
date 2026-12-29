# TODO

## Shell and development

- [ ] `devel` - GitHub stars
- [ ] `tui.fish`
- [ ] `broot`
- [ ] `man dotfiles`

## GPG

- [ ] Give each host its own GPG signing subkey, as with SSH keys.
      Keep the primary secret key offline and install only the host's own secret subkey.
      Verify that GitHub recognizes commits signed on each host and that a lost
      host's subkey can be revoked without replacing the others.

## Arch package migration

Review `../archrc-rxrc/archutil.yml` one package at a time against `../archrc/config/`.
Track retained packages in `next-*`.
The old install command selects `main user gui`, not `next`,
so a package can belong to both sets.
Move a package to `legacy-*` only after verifying its replacement or deciding
its functionality is no longer needed.

- [ ] Desktop: check whether Mango can hide the idle cursor like `unclutter`.
      Then review the rest of `window-manager` and `xorg`.
- [ ] GUI applications: review the `graphical` group.
- [ ] Fonts: compare with Noto and FiraCode Nerd Font.
- [ ] Terminal and development: review `core`, `tools`, `terminal`, `neovim`,
      `devel`, and `development`.
- [ ] System and hardware: review power, Bluetooth, storage, firmware,
      graphics, and host-specific packages.
- [ ] Printing and documents: review CUPS, HPLIP, TeX, and KindleGen.
- [ ] Other: review `servers`, `build`, and `archutil`.

## Physical hardware

Configure each physical host when it is available for testing.
Keep drivers and system power settings in `../archrc/` and Mango settings and keybindings here.

- [ ] Configure the GPU drivers for each host.
- [ ] Set up monitor profiles for the built-in display and external monitors.
- [ ] Configure backlight control and test the brightness keys.
- [ ] Decide what closing the lid should do with and without an external monitor.
- [ ] Configure suspend and verify that the session stays locked after resume.

## GUI configuration and systemd user units

- [ ] Update `AGENTS.md` to reflect that we check each GUI application separately.
- [ ] Decide how to manage optional systemd user units when applications are installed or removed.
      Review how `home/.chezmoiignore`, `home/.chezmoidata/systemd.yaml`,
      and `home/.chezmoiscripts/run_onchange_after_units.fish.tmpl` decide which unit files to install and which units to enable.
      Use a host with Mango but no Waybar as a test case.

## Desktop secrets

- [ ] Replace GNOME Keyring's Secret Service with `pass` and `pass-secret-service-bin`
      to store each secret in a separate encrypted file and reuse `gpg-agent`.
      Verify that Helium can store and retrieve credentials before switching.

## Mango

- [ ] Rotate wallpapers automatically during the session.
- [ ] Bind `Super+Shift+Space` to cycle layouts in reverse.
- [ ] Bind `Print` to save a full-screen PNG to `~/drive/screenshots/<hostname>/`
      with a timestamped filename.
      Show the filename in a notification on success and report capture failures.
- [ ] Bind the media and hardware keys for volume, playback, and brightness.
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
