# Neovim Config

## Development

From the dotfiles repository root, run `just format-nvim` and
`just check-nvim`. Reserve the aggregate recipes for final or repo-wide
validation.

## Standalone Install

The included Neovim config may be installed independently

```console
curl -fsSL https://raw.githubusercontent.com/razor-x/dotfiles/main/nvimrc.sh | sh
```

To install it as an isolated app,
pass the desired `NVIM_APPNAME` as the first argument

```console
curl -fsSL https://raw.githubusercontent.com/razor-x/dotfiles/main/nvimrc.sh | sh -s -- razor-x
```

## Atlas repository inventory

On first use, Atlas reads `*.json` in `$XDG_CONFIG_HOME/repository.d`
(default: `~/.config/repository.d`). Chezmoi exports the `repoRoot` and `repos`
fields from `.chezmoidata/repository.yaml` to `10-dotfiles.json`. To add private
repositories, copy `dot_config/repository.d/10-dotfiles.json.tmpl` into the
private chezmoi project as `dot_config/repository.d/50-private.json.tmpl` and
provide that project's own `repoRoot` and `repos` data.

Atlas uses each primary GitHub `url` to map `owner/repo` to its local `path`.
Paths are relative to `repoRoot`, which can be absolute or relative to home
(`.` means home). Later filenames override earlier paths; explicit Atlas
`pulls.repo_config` options still win. No Lua fragments are executed.

## mini.nvim

The configuration uses individual mini.nvim modules.
For mappings and commands, see [the Neovim help](doc/dotfiles.txt).

✅ Used · 🔀 Alternative · ➖ Not relevant

| Status | Module              | Purpose or alternative                  |
| :----: | ------------------- | --------------------------------------- |
|   ✅   | `mini.ai`           | Text objects                            |
|   ✅   | `mini.basics`       | Editor defaults                         |
|   ✅   | `mini.bracketed`    | Navigation with square brackets         |
|   ✅   | `mini.bufremove`    | Buffer removal                          |
|   ✅   | `mini.cmdline`      | Command-line editing                    |
|   ✅   | `mini.completion`   | Completion and signature help           |
|   ✅   | `mini.extra`        | Additional text objects                 |
|   ✅   | `mini.icons`        | Icons                                   |
|   ✅   | `mini.indentscope`  | Indentation scopes                      |
|   ✅   | `mini.keymap`       | Multistep mappings                      |
|   ✅   | `mini.move`         | Moving lines and selections             |
|   ✅   | `mini.pairs`        | Automatic delimiter pairing             |
|   ✅   | `mini.snippets`     | Snippet expansion                       |
|   ✅   | `mini.statuscolumn` | Status column                           |
|   ✅   | `mini.surround`     | Editing surrounding delimiters          |
|   ✅   | `mini.trailspace`   | Trailing whitespace                     |
|   ✅   | `mini.visits`       | File history alongside Harpoon          |
|   🔀   | `mini.animate`      | Kitty or Neovide                        |
|   🔀   | `mini.base16`       | Catppuccin                              |
|   🔀   | `mini.clue`         | `which-key.nvim`                        |
|   🔀   | `mini.colors`       | Catppuccin                              |
|   🔀   | `mini.comment`      | Built-in commenting                     |
|   🔀   | `mini.deps`         | `lazy.nvim`                             |
|   🔀   | `mini.diff`         | `gitsigns.nvim`                         |
|   🔀   | `mini.files`        | `oil.nvim` and Snacks explorer          |
|   🔀   | `mini.fuzzy`        | Snacks picker's matcher                 |
|   🔀   | `mini.git`          | Neogit                                  |
|   🔀   | `mini.hipatterns`   | `nvim-colorizer.lua` for color previews |
|   🔀   | `mini.hues`         | Catppuccin                              |
|   🔀   | `mini.jump`         | Built-in character motions              |
|   🔀   | `mini.jump2d`       | `flash.nvim`                            |
|   🔀   | `mini.notify`       | `vim.notify`                            |
|   🔀   | `mini.operators`    | Native operators and `substitute.nvim`  |
|   🔀   | `mini.pick`         | Snacks picker                           |
|   🔀   | `mini.sessions`     | `auto-session`                          |
|   🔀   | `mini.splitjoin`    | `treesj`                                |
|   🔀   | `mini.tabline`      | Built-in tab line                       |
|   ➖   | `mini.align`        | Interactive text alignment              |
|   ➖   | `mini.cursorword`   | Highlighting the word under the cursor  |
|   ➖   | `mini.doc`          | Help file generation                    |
|   ➖   | `mini.map`          | Buffer overview                         |
|   ➖   | `mini.misc`         | Miscellaneous utilities                 |
|   ➖   | `mini.starter`      | Start screen                            |
|   ➖   | `mini.statusline`   | Status line                             |
|   ➖   | `mini.test`         | Plugin testing                          |

## Architecture

1. Every `plugins/*.lua` file must export a `LazySpec`.

   - The `plugins/*.lua` files are organized by interface, not by individual plugin.
   - Every such file must include at least one real plugin that justifies the file.

1. Built-in mappings belong in the corresponding interface's plugin spec.

   - Use `init` for built-in options or mappings that must be set before or independently of plugin setup.

1. Plugin-specific mappings should live on the corresponding plugin spec whenever possible.

   - Use `keys` for plugin entrypoint mappings when possible.
   - Use `config` for plugin-dependent mappings or setup.

1. Toggles use `yo{key}` for global state. When a toggle supports buffer- or window-local state, replace `y` with `\` for its local form: `\o{key}`.

1. Annotate a plugin's config with its LuaLS module and config type immediately before `opts` when the plugin publishes them:

   ```lua
   ---@module "plugin-module"
   ---@type PluginConfig
   opts = {}
   ```

1. When a plugin creates a Lua global, add its library path and global name to the `lazydev.nvim` `library` list in `init.lua` so LuaLS loads that plugin's types when the global is used.
