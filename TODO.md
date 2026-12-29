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

## Neovim

### Keybindings

#### Tasks

- [ ] Add descriptions to keybindings.
- [ ] Provide an alternative for each shadowed mapping, e.g., `i_CTRL-K`.
- [ ] Map `<C-h>` to `<BS>` in the picker and FZF.
- [ ] Remap Alt bindings in Snacks explorer and check other plugins for Alt bindings.
      Reserve Alt for Kitty.

#### Ideas

- `<C-Enter>` - Open an action menu.
- `<leader><leader>` - Use a second leader press like Ctrl+Shift for less common actions.

#### Leader namespaces

| Prefix                    | Namespace                |
| ------------------------- | ------------------------ |
| `<leader>c`               | Editor state and history |
| `<leader>d`               | Development              |
| `<leader>f`               | Files and finding        |
| `<leader>g`               | Git and GitHub           |
| `<leader>r` / `<leader>R` | Harpoon                  |
| `<leader>t`               | Reference and tooling    |

#### Open leader keys

| Group     | Available keys after `<leader>` |
| --------- | ------------------------------- |
| Lowercase | `m` `v`                         |
| Uppercase | `B` `C` `G` `M` `T` `V` `X`     |
| Digits    | `0-9`                           |

Open punctuation slots on the main keyboard (including shifted punctuation,
not shifted digits such as `@`):

- `<leader>;`
- `<leader>'` / `<leader>"`
- `` <leader>` `` / `<leader>~`
- `<leader>-` / `<leader>_`
- `<leader>+` (`<leader>=` is already used for the expression register)
- `<leader>[` / `<leader>{`
- `<leader>]` / `<leader>}`
- `<leader>\` / `<leader>|`
- `<leader>,` / `<leader><lt>` (literal `<`)
- `<leader>.` / `<leader>>`

Already occupied: `<leader>:` (command-line history), `<leader>/` and
`<leader>?` (forward/backward search history), and `<leader>=`.
`<leader><leader>;` is an alias for `<leader>:`, but `<leader>;` itself is open.
The local leader is `'`; that does not occupy `<leader>'`.

`<leader>O` is a trial alias for `<leader>o`.
Keep both until the uppercase mapping proves comfortable.

#### Ctrl mappings

| Key     | Decision | Action                                                                                               |
| ------- | -------- | ---------------------------------------------------------------------------------------------------- |
| `<C-y>` | Keep     | Scroll up one line                                                                                   |
| `<C-b>` | Remapped | Scroll down one line via `<C-e>`                                                                     |
| `<C-e>` | Remapped | Mark actions                                                                                         |
| `<C-f>` | Remapped | Fold actions                                                                                         |
| `<C-g>` | Remapped | Toggle folds in Normal mode, picker actions in Insert mode, toggle Flash search in Command-line mode |
| `<C-r>` | Remapped | Set a mark                                                                                           |

#### Remapping ideas

| Key       | Notes                                                                             |
| --------- | --------------------------------------------------------------------------------- |
| `Z`       | I almost always use something other than Backspace to delete text in Normal mode. |
| `H` / `L` | Top and bottom of the screen rarely justify two home row keys.                    |
| `C` / `D` | Convenient shortcuts for `c$` and `d$`.                                           |
| `-`       | I rarely jump to the first nonblank character on the previous line.               |
| `\|`      | Exact-column motion is mainly useful in macros and fixed-width text.              |
| `:`       | Replace with register contents.                                                   |
| `~`       | Toggling one character's case is less useful than the `g~` operator.              |
| `X`       | Use for exchange since `dh` already deletes backward.                             |
| `s`       | Use for Flash since `cl` covers the default.                                      |
| `S`       | Restore the default mapping.                                                      |
| `m` / `M` | Remap to move.                                                                    |

### Feature ideas

- [ ] Unicode name and glyph completion.
- [ ] Rainbow coloring for nested delimiters.
- [ ] Consider `quicker.nvim` for editing quickfix entries.
      I prefer the native quickfix UI.
- [ ] Run `rg` across the project and show matches in quickfix.
- [ ] Find and replace across a project, all open files, or a directory.

### Migration

#### Active work

##### Formatting and linting

- [ ] Add project-aware formatter/linter detection.
  - The idea is to inject via chezmoi repo data what auto formatters to enable into nvim data dir
  - Only autoformat if in a .git repo in the allow list
  - Always autoformat using normal detection if not in a git repo

##### Navigation parity

- [ ] Audit `vim-unimpaired` behavior against `mini.bracketed`, `mini.move`, and custom toggles.

  - Check argument, buffer, file, tag, quickfix, location, conflict, and jump navigation.
  - Check blank-line insertion and line-moving operations.
  - Check option toggles.
  - Restore only operations still used.

- [ ] Restore quickfix/location-list toggles.

  - Old behavior: `<Leader>xx` toggled quickfix; `<Leader>xl` toggled location list.
  - New pickers inspect lists but do not toggle native list windows.
  - Implement directly with built-in `copen`/`cclose` and `lopen`/`lclose` if still wanted.

##### Editor behavior

- [ ] Make trailing-whitespace handling follow EditorConfig.

  - Verify native EditorConfig support for `trim_trailing_whitespace`.
  - Do not restore unconditional trim-on-save.
  - Keep `mini.trailspace` for visualization/manual trimming.

- [ ] Restore project-local spellfiles.

  - Detect `.spellfile.utf-8.add` beside the current file.
  - Restore `:Mklocalspell`.
  - Preserve the old `$VIM_LANG` override for `spelllang` if it is still used.
  - Keep spell disabled in terminal buffers.

- [ ] Verify Markdown frontmatter highlighting.

  - Test YAML frontmatter with Tree-sitter Markdown.
  - Add a minimal override only if highlighting is broken.

- [ ] Restore Unicode name/glyph completion.

  - Support finding a character by Unicode name and inserting the glyph.
  - Preserve the old name/glyph display toggle if it remains useful.

##### Marks and symbols

- [x] Use Snacks for the marks picker and `guttermarks.nvim` for sign-column visualization, navigation, current-line toggles, and deletion.

- [ ] Decide whether a persistent symbol sidebar is needed.

  - First evaluate Snacks LSP symbols.
  - Check whether ctags-based symbols are still needed when no LSP is active.
  - If a sidebar is genuinely useful, evaluate Aerial as the Tagbar replacement.
  - Do not add another plugin solely for duplicate symbol search.

##### Visual structure

- [ ] Add rainbow delimiters.

  - Evaluate `rainbow-delimiters.nvim`.
  - Preserve a global/buffer toggle consistent with existing `yo...`/`\o...` conventions.

- [ ] Validate the Tree-sitter folding workflow.

  - Test fold accuracy, performance, persistence, and fold text.
  - [x] Restore fold mappings and add `nvim-origami` for fold UX.
  - Keep native Tree-sitter folds unless a concrete gap justifies `nvim-ufo`.

##### Language support

- [ ] Restore Clojure workflows not covered by `clojure_lsp`.

  - Restore Fireplace and Salve for REPL/project integration.
  - Restore structural sexp editing and its regular-people mappings.
  - Verify whether clojure-lsp already covers formatting and diagnostics.
  - Restore cljfmt, Eastwood, or async omni only where LSP does not replace them.

- [ ] Restore modern Haskell tooling.

  - Prefer Tree-sitter and Haskell Language Server over the old hdevtools/neco-ghc setup.
  - Add formatting or test integration only if needed.

- [ ] Restore VimTeX.

- [ ] Restore Hugo template and MJML filetype detection.

  - Detect Hugo templates in HTML and Markdown files.
  - Treat `*.mjml` as HTML unless dedicated MJML support is added.

#### Decide later

- [ ] Consider adding Snacks LSP pickers under `<Leader>` for definitions,
      declarations, references, implementations, type definitions,
      incoming calls, and outgoing calls.
- [ ] Decide whether an in-editor test runner is still useful.
  - Old workflow used `vim-test`, Neoterm, and `<Leader>r...` mappings.
  - Choose a modern runner only after identifying the tests that should run inside Neovim.
- [ ] Explore a picker-based replacement for Projectionist alternate-file navigation.
  - Prefer a Snacks/FZF picker source over restoring Projectionist.
- [ ] Consider restoring thesaurus lookup.
- [ ] Consider Ruby `ri` documentation lookup.
- [ ] Add Ruby Bundler integration only if needed.
- [ ] Add JavaScript/CSS Emmet expansion and automatic tag closing only if needed.
- [ ] Add Python Simpylfold only if needed.
- [ ] Restore PHP four-space filetype indentation only if needed.
- [ ] Consider Terraform tooling and completion.
- [ ] Consider API Blueprint, GraphQL, and Riot-specific support when those filetypes are used again.
- [ ] Decide whether to restore `vim-abolish` functionality.
  - Restore the old `cr...` case-coercion mappings if still wanted: `crc` camelCase, `crp`/`crm` PascalCase/MixedCase, `crs`/`cr_` snake_case, `cru`/`crU` SNAKE_UPPERCASE, `crk`/`cr-` kebab-case, and `cr.` dot.case.
  - These plugin-provided mappings were not replaced by `substitute.nvim`.
  - Also check whether abbreviation and enhanced substitution commands were used.
- [ ] Decide whether to restore searching for the current visual selection with `*`/`#`.
  - The old config provided this through `vim-visual-star-search`; Neovim does not provide equivalent visual mappings by default.
- [ ] Decide whether a unified documentation lookup should replace `investigate.vim`.
  - Existing LSP, help, and man-page pickers cover parts of the workflow but not one combined lookup command.
- [ ] Decide whether to remap `mini.ai`'s `an`/`in` and `al`/`il` to `aN`/`iN` and `aL`/`iL`,
      and disable `g[`/`g]` to preserve native Neovim mappings.
- [ ] Decide whether to keep both `gs` and `ys` for `mini.surround` in Normal mode.
- [ ] Decide whether to bind `<Leader>xs` to `:AutoSession search` to select and restore a session.
- [ ] Disable `mini.completion`'s default `<A-Space>` mapping for fallback completion.
- [ ] Decide whether `<C-j>` should insert a pair-aware newline with `mini.pairs`
      when there is no completion item or snippet tabstop to advance to.
- [ ] Finish configuring `mini.completion` and review insert-mode fuzzy completion parity.
  - Old FZF mappings completed lines, paths, and dictionary words.
  - The new config has native path completion but no explicit fuzzy line or dictionary completion.
- [ ] Decide whether to restore the old LaTeX `$...$` pair rules.
  - `mini.pairs` replaces general Lexima behavior, but the old config added filetype-specific dollar-pair insertion, escape, and deletion.
- [ ] Decide whether `mini.pairs` needs a buffer-local enable/disable toggle.
  - The old `yoe` mapping toggled Lexima per buffer and Lexima was disabled for Clojure.
- [ ] Review Fugitive-only workflows before removing it permanently.
  - Main Git status, diff, log, commit, stage, and unstage workflows are covered.
  - Check whether Git-aware move, remove, edit, and blame commands still matter.

#### Intentionally omitted / no action

- [x] Vim-repeat: rely on modern plugin repeat support.
- [x] Airline tabline: intentionally omitted.
- [x] Promptline/tmuxline: intentionally omitted.
- [x] Old clipboard mappings: intentional workflow changes.
- [x] Mason/LSP provisioning: tools are managed externally.
- [x] General Neoterm runner: intentionally omitted.
- [x] Node local-bin/NVM, pyenv, and rbenv PATH management: obsolete; manage these outside Neovim.
- [x] Changelog macro: obsolete.
- [x] Old terminal-mode escape/navigation mappings: no longer needed.
- [x] Old `'`/`` ` `` mark-jump swap: obsolete.
