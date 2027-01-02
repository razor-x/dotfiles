# Repository guide

## Chezmoi source

This repository is a chezmoi source tree; `.chezmoiroot` maps `home/` to the
managed home directory.

- Keep inspection and verification of managed configuration inside this
  repository. Treat files under `home/` as authoritative; installed copies
  under `$HOME` are outside the working boundary.
- For sandbox capabilities, inspect
  `home/dot_config/nono/exact_profiles/`, starting with the active profile and
  the profiles it extends, to determine allowed paths instead of probing paths
  outside the repository.
- Use `exact_` by default for new managed directories, including nested ones.
  Omit it when you know or suspect the directory is shared with another tool
  or contains user-managed files that chezmoi would delete.
- Preserve existing chezmoi source attributes such as `dot_`, `exact_`,
  `executable_`, and `symlink_`.
- Treat `*.tmpl` files as Go templates rendered by chezmoi.
- Check each GUI application separately with `lookPath` in `home/.chezmoiignore`.
  When only an integration is optional, check its executable in the template
  that configures it.
- In `home/.chezmoiscripts/`, assume tools are required unless explicitly optional.
  Fail if a required tool is missing and skip missing optional tools.
  At the top level of Fish scripts, group commands that need a tool inside
  `if type --query <tool>`.
  For required tools, use the matching `else` to say which operation cannot run
  and `return 1`.
  Use early returns for script-wide preconditions.
  Fish functions can also return early when a tool is missing.
  In scripts, reserve `lookPath` for optional tools whose installation or
  removal should trigger `run_onchange` on the next apply.
- When removing a managed source outside an `exact_` directory, add its target
  path to `home/.chezmoiremove`.
- Install systemd user units and drop-ins unconditionally.
  In `home/.chezmoidata/systemd.yaml`, list required units under `enable` and
  map each `optional` unit to the executables it needs.
  On apply, enable an optional unit if all its executables are present and
  disable it otherwise.
  When retiring a unit, move its name from `enable` or `optional` to `disable`.
  Keep it there so machines that skip updates still disable the unit.
- Regenerate `bootstrap.sh` with `just generate`.

## Workflow

1. Inspect comparable code before editing and follow its established patterns.
   When introducing or replacing a convention, search the repository for all
   applicable sites and migrate them together. If that exceeds the requested
   scope, propose a separate migration instead of introducing a local variant.
1. Make the smallest source change that covers the request.
   Preserve existing names, grouping, and formatting unless the change requires otherwise.
   Keep named variables rather than inlining their values into commands.
   Keep one item per line in lists that already use that format.
1. In `README.md`, document actions the user must take.
   Include automatic behavior and implementation details only when they affect
   a decision the user needs to make.
1. Prefer direct file writes. Use temporary-file staging and atomic replacement
   only when partial writes or concurrent access pose a concrete, significant
   risk, not as boilerplate for small, regenerable configuration files.
1. Write fallbacks in priority order, with the default last.
   Use the first applicable value and assign it once.
1. Use full `--long` CLI flags whenever the command supports them.
1. Manually wrap fish and shell commands at 80 columns in scripts and the justfile.
1. Keep ad hoc verification scripts and tests in a temporary directory outside
   the repository. Add persistent tests only when explicitly requested or when
   the affected component already has an established convention of testing that
   kind of change; follow that convention and location. `tools/` is not a
   catch-all test directory, and existing ad hoc tests do not establish a
   convention for unrelated components.
1. When adding a tool, add its native configuration check to `just check-config`
   if the tool provides one.
   Validate the rendered configuration from this checkout and report skips
   for optional tools that aren't installed.
1. While working in Pi, Neovim, or `tools`, use the matching focused recipes:
   `just format-pi` / `check-pi`, `format-nvim` / `check-nvim`, or
   `format-tools` / `check-tools`.
1. Use `just format` and `just check` for repo-wide changes and final
   validation; every reported failure is fixed or called out before completion.
1. Assume the user will apply managed changes. When live synchronization would
   help, ask the user to run `just watch` in their own terminal. Pi
   self-modification follows its nested on-the-fly synchronization workflow.

## Major configurations

### Neovim

- Read `home/dot_config/exact_nvim/README.md` before changing Neovim; its
  architecture, typing, and plugin-global registration rules are completion
  criteria.
- Keep `exact_lua/exact_plugins/*.lua` organized by interface. Preserve the
  standalone path in `init.lua`, where the generated `dotfiles` module may be
  absent.
- Define Lua module helpers as `M` methods after the module's primary
  declarations and before its return.
  Follow the stepdown rule: put callers before their helpers and list helpers
  at the same level in the order they are first called.
  Use deferred callbacks when a table declared earlier needs to call them.
- Update `doc/dotfiles.txt` with user-facing mapping changes. Treat
  `.lazy-lock.json` as pinned input and change it only for an explicit plugin
  upgrade.

### Pi

- Follow the Pi instructions in `home/.chezmoitemplates/pi/` before editing Pi
  instructions, local extensions, or local skills.
- Put installed extension packages in `exact_npm`; put custom TypeScript in
  `extensions/exact_local` and custom skills in `skills/exact_local`. Keep
  package manifests and lockfiles together.
- Validate custom extension changes with `just format-pi` and `just check-pi`;
  the aggregate recipes also include them.

### Kitty

- Keep `kitty.conf.tmpl` as the composition root: aliases, includes, theme, and
  font template data. Put ordinary preferences in `preferences.conf.tmpl`,
  keyboard mappings in `keymap.conf`, mouse mappings in `mouse.conf`, and the
  modal keyboard layer in `oneshot.conf`.
- Keep equivalent actions in `keymap.conf` and `oneshot.conf` behaviorally
  aligned. Search Neovim and Fish before changing shared terminal chords or
  smart-splits integration.
- Treat `current-theme.conf` and external kitten files as generated. Local
  kittens are typed Python entry points using Kitty's `main` and
  `@result_handler` protocol.

### Fish

- Keep shell startup policy in `home/dot_config/fish/config.fish`. Put
  autoloaded integrations in
  `home/dot_local/share/exact_plugin/exact_fish/exact_conf.d/` and one
  autoloadable function per matching filename in `exact_functions/`.
- Guard interactive integrations with `status is-interactive`. Use `.tmpl`
  only when chezmoi must render data or command output.
- Quote runtime scalars as `"$var"` to pass one argument even when unset.
  Leave lists such as `$argv` unquoted when each element is a separate argument.
  Use `if $flag` for flags explicitly set to `true` or `false` on every path
  before use. Fish runs the flag as a command; still quote it as an argument.
- Use `--function` for variables scoped to a Fish function, including `read`
  destinations.
- For chezmoi values in Fish strings, put single quotes at the call site:
  `'{{ $value | includeTemplate "fish-quote" }}'`. The helper escapes
  backslashes and apostrophes inside the string.
  Pass values to embedded languages (such as `yq`) as data, not source code.
- Keep third-party and local plugin declarations in
  `home/dot_config/fish/fish_plugins`; local Fish code belongs to the `fish`
  plugin tree above.

### Keybindings

Every window manager shortcut must include Super.
Never combine Super with Alt, even with other modifiers.
Without Super, reserve Alt for Kitty and Ctrl for the active application.
Use Shift as an additional modifier.

Terminal keybindings span Neovim, Kitty, and Fish.
Before assigning or changing one, search all three configurations for the chord
and preserve intentional parity or conflict handling.
