# TODO

## Shell and development

- [ ] Find tools under `home/` that `just check-config` doesn't cover yet.
      Add their native configuration checks to `tools/check_configs.fish` where available.
- [ ] Check the first chezmoi apply with no existing `environment.d` files.
      In an isolated render, `home/.chezmoitemplates/user_env_hash` returned an
      empty value and the systemd environment generator rejected `USER_ENV_HASH`.
      Verify the first and second applies before changing the hash logic.
- [ ] Replace aura with paru.

### Needs clarification

- [ ] Clarify what `devel` should do with GitHub stars.
- [ ] Identify which `smol.fish` changes are still wanted beyond Paru support.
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
