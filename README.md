# User Land Configuration

My user land configuration managed with [chezmoi].

## Requirements

These dotfiles are designed to work on Arch Linux with the packages defined
by my [Arch Linux Configuration][archrc] and [XDG user environment variables][pam_env.conf].

## RTFM

```sh
man dotfiles
```

<!-- begin man page -->

### Description

I use Fish in Kitty locally and Fish in Zellij over SSH.
The examples below use my interactive Fish shortcuts.
Press Space after an abbreviation to see the command it expands to,
or Ctrl+Space to insert a space without expanding it.
`abbr --show` lists abbreviations.
For shortcuts that don't expand, try `type d` to see how `d` works.

### Getting around

- `jj dotfiles` expands to `z dotfiles` and jumps to a directory with zoxide.
  `zz` repeats the last query.
- `l` lists file details with `eza`, `la` includes hidden files,
  and `ll` prints one name per line.
- `d` opens Yazi and changes the shell's directory to the one you quit from.
  Press `e` to edit a file, Tab to select it and advance,
  or `C` to compress the selection into a 7z archive.
- `gcd` takes you to the root of the current Git worktree.

### Finding and reading files

Press Ctrl+Shift+Space at the Fish prompt to pick a path with `fzf`.
Inside a Git worktree, the picker, `fd`, and `rg` include hidden files
but still respect ignore rules.

- `f config` finds files and directories by name with `fd`.
- `a config` searches file contents with `rg`.
  Use `a --files-with-matches config` to list just the filenames.
- `rga config` also searches inside PDFs, office documents, and archives.
  To extract an archive, use `x archive.zip` (`ouch`).
- `v README.md` pages through the file with syntax highlighting (`bat`).
  `c README.md` prints it without a pager.
  Use `md` to browse rendered Markdown with Glow.

### Recalling and editing commands

Three Fish shortcuts change meaning once you start typing:

- Ctrl+R searches history with Atuin at an empty prompt.
  Otherwise it moves back one word.
- Ctrl+A opens Fish's history pager at an empty prompt.
  Otherwise it moves to the start of the line.
- Ctrl+W opens navi's cheat sheets at an empty prompt.
  Otherwise it deletes the preceding word.

In insert mode, Backspace moves left, Ctrl+L moves right,
and Ctrl+H deletes the character to the left.
Use Ctrl+I and Ctrl+O to move by path component and Ctrl+Backspace to delete one.
Ctrl+B opens the command in the editor.
In normal mode, use `vv` instead.

Use `t rg` to look up ripgrep examples with `tldr`.
Ctrl+/ opens the manual for the command at the prompt.
Typing `--help` followed by Space adds a pipe to `bat` for syntax highlighting.

### Copying commands and output

To share a command and its output, run it in Kitty, then press Ctrl+Shift+Y
at the Fish prompt to copy the last history entry.
Press Alt+Shift+X to prefix the clipboard text with `$` and append the last
nonempty output.
For just the output, press Alt+X.

- Ctrl+Y copies the command you're editing without running it.
- `cc README.md` copies the file contents.
  Pass a directory instead to select files with `fzf` and preview them with `bat`.
- Ctrl+Comma pipes the clipboard into the command you're editing.
  Ctrl+Period pipes the result back to the clipboard.
  For example, type `jq '.name'` (`jaq`), press both shortcuts in order,
  then press Enter to extract a field from copied JSON.
- To filter output before copying it, press Ctrl+G to append a pipe to `rg`,
  type a pattern, then press Ctrl+Period.
  Use Ctrl+Q instead of Ctrl+Period to send the output to a pager.

### Running commands in Kitty

Type a command at the Fish prompt and choose where to run it:

- Ctrl+Enter runs it in a new split and Ctrl+Shift+Enter in a new tab.
  Both close when the command exits.
- Shift+Enter gives the command the whole tab until it exits,
  then restores the previous layout.
  Try it with `gg` (`gitui`).

Alt+Shift+O opens Neovim and Alt+Shift+P opens Pi under nono.
If the program is already running in the current tab, Kitty focuses it instead.
Alt+E opens the scrollback in Neovim and Alt+O opens just the last command's output.

### Splits and tabs

Use `h`, `j`, `k`, and `l` for left, down, up, and right.
Hold Ctrl+Shift to move between Kitty windows or Zellij panes and Alt to resize.
In Neovim normal mode, hold Ctrl without Shift to move across both editor
splits and terminal panes.

Press Ctrl+S, release it, then press one of these keys in Kitty or Zellij:

- `j` splits below and `l` splits to the right.
- Tab opens a tab and Shift+Tab closes it.
- `p` and `n` switch to the previous and next tabs.
- `e` opens the scrollback in the editor.

Over SSH, Fish attaches to a Zellij session named `ssh`, creating it if needed,
unless you're already in tmux or Zellij.
Kitty forwards Ctrl+S to the remote session.
Ctrl+S then `d` detaches from Zellij.
In Kitty the same keys move the window to a new tab.

### Editing in Neovim

Space is the leader key.
See `:help dotfiles-mappings` for more shortcuts.

- In insert mode, Backspace, Ctrl+L, and Ctrl+H work as they do in Fish.
  Ctrl+K starts a new line and Enter returns to normal mode.
- Press Space then `a` to search the working directory,
  or Space then `cw` to search for the current word or selection.
  In the picker, press Ctrl+G then `i` to include ignored files.
- In insert mode, press Ctrl+F to complete a path or Ctrl+F twice to pick a file
  and insert its path relative to the working directory.
- Use `yo` for global toggles and `'o` for local ones.
  For example, `yow` toggles wrapping globally and `'ow` only in this window.
- Space then `s` saves a changed file.
  Space then Enter closes the window.

### Working on a branch

Use `gs topic` to switch branches in place or `ws topic` to work in a separate
worktree under `.worktrees/`.
Both create the branch if needed.
Use `w list` to see which branches Worktrunk has checked out.

**My Fish wrapper makes `git diff` and `git show` ignore whitespace changes.**
Use `command git diff` to see them, especially when reviewing indentation.

- `gdpr` shows changes in the working tree since the branch diverged from local `main`.
- At the Fish prompt, Ctrl+Shift+P starts `git add --patch`.
  Ctrl+Shift+U shows the staged diff.
  Use `command git diff --cached` to include whitespace changes.
- In Neovim, press Space then `gm` to review against `origin/main` or Space then
  `gr` to review the current pull request in Diffview.
  Edit on the right, then press Ctrl+Tab to mark the file reviewed and advance.
  Ctrl+Shift+Tab undoes the last review mark.
- To ask Pi about a change, press Ctrl+Space in normal or visual mode to open
  the Pi dialog with the current line or selection.
  To leave feedback in the file instead, type `''` in normal mode to insert a
  `REVIEW` comment above the current line.

### Running project tools

- `j --list` lists the project's `just` recipes and `j check` runs its `check` recipe.
- Without a project recipe, use Delve's Fish functions.
  For example, `format main.py`, `check main.py`, and `run main.py` choose tools
  based on the file extension.
- `m ls` lists tool versions managed by mise.
  `nr test` and `pnr test` run the `test` script with npm and pnpm respectively.
- `srv` serves the current directory over HTTP.
  Use `h` (`xh`) to inspect a response or `dl` to download it.

### Managing Arch packages

With Aura installed, `pacin` opens an `fzf` picker for the `core` and `extra`
repositories with package details in the preview.
Use `pacin name` to skip the picker or `aurin name` to install from the AUR.

`pacupg` upgrades repository packages and `aurupg` upgrades AUR packages.
Use `pacdelta` to review configuration changes with `pacdiff` and `delta`.

### Changing the configuration

`dotfiles` changes to the chezmoi source directory (`home/` in this repository).
Use `chezmoi source-path ~/.config/kitty/keymap.conf` to find the source for
an installed file.

- `dot_config/fish/config.fish` controls Fish startup.
  To find the local plugin files, run `f tui.fish` for aliases and abbreviations
  or `f fish_user_key_bindings.fish` for keybindings.
- In `dot_config/exact_kitty/`, edit `keymap.conf` for direct shortcuts and
  `oneshot.conf` for Ctrl+S sequences.
- Files ending in `.tmpl` are Go templates.
  To see what chezmoi will install, run `chezmoi cat ~/.config/kitty/kitty.conf`.

Edit the source, then run `chezmoi diff` to preview changes and `just apply`
to install them.
`just watch` forces an apply on each change, so edits to installed files can be lost.

To change colors without editing templates, run `theme light` or `theme dark`.
`theme mocha` also selects Catppuccin.
`theme --reset` removes the overrides.
Each runs `chezmoi apply`.

<!-- end man page -->

## Daily operations

### Update to the latest version

```sh
dotupg
```

### Change to the source directory

> [!IMPORTANT]
> When removing source files that are not under an `exact_` path,
> add the removed files to `.chezmoiremove`.

```sh
dotfiles
```

#### Apply changes

```sh
just apply
```

#### Watch for and apply changes

```sh
just watch
```

#### Reset state and reapply

```sh
just reset
```

## Bootstrap a new machine

Initialize chezmoi

```sh
chezmoi init --apply --source ~/config/dotfiles razor-x
```

Restart the machine

```sh
sudo reboot
```

### Add public key to GitHub

Since this is a new machine, it is assumed to have a new SSH public-private key pair.
The public key needs to be added to the owner's GitHub account,
which will allow chezmoi to populate it into `~/.ssh/authorized_keys`.

#### Option A: Login locally

> [!TIP]
> This requires a GUI with a default web browser and the GitHub CLI.

Login to GitHub which will open a web browser and then prompt you to add the new SSH key to your account.

```sh
gh auth login --insecure-storage --git-protocol ssh --scopes workflow
```

#### Option B: Use a trusted device

> [!TIP]
> Since chezmoi has already installed the `~/.ssh/authorized_keys` file,
> you can use an authorized device that is already logged into GitHub
> to upload the public key.

From the trusted device, copy over the public key to the new machine

```text
$ scp new-host:.ssh/id_ed25519.pub
$ gh ssh-key add id_ed25519.pub
$ rm id_ed25519.pub
```

### Update the remote to SSH

GitHub will not allow cloning a public repo over SSH unless the SSH key is attached to an account.
Now that the new public key is added to GitHub, update the origin to use SSH

```sh
cd ~/config/dotfiles &&
  git remote set-url origin git@github.com:razor-x/dotfiles.git &&
  git fetch
```

### Import GPG key

Copy the ASCII armored private key over to the new machine

```text
$ gpg --export-secret-keys --armor <email_address> > private.key
$ scp private.key new-machine:
$ rm private.key
```

On the new machine, import the key

```sh
cd ~/ &&
  gpg --import private.key &&
  rm private.key
```

Then trust the key

```text
$ gpg --edit-key <email_address>
gpg> trust
Your decision? 5 (Ultimate trust)
Do you really want to set this key to ultimate trust? (y/N) y
gpg> quit
```

Reapply the dotfiles

```sh
chezmoi apply
```

### Add an SSH passphrase

After a new system is setup it may still have an SSH key without a passphrase.
Add a passphrase

```sh
ssh-keygen -p -f ~/.ssh/id_ed25519
```

### Login to Atuin

Set the Atuin sync address

```text
$ set --export ATUIN_SYNC_ADDRESS https://atuin.example.com
```

Enable Atuin sync by logging in with your password and encryption key

```sh
chezmoi apply &&
  atuin login --username $USER &&
  atuin sync
```

### Add a GitHub packages token

Create and copy a
[new personal access token (classic)](https://github.com/settings/tokens/new)
with `read:packages` scope and name `<Hostname> Packages`

```fish
set --export GITHUB_PACKAGES_TOKEN (fish_clipboard_paste) \
    && chezmoi apply
```

### Reboot

Reboot the machine

```sh
sudo reboot
```

## License

These configuration files are licensed under the MIT license.

## Warranty

This software is provided by the copyright holders and contributors "as is" and
any express or implied warranties, including, but not limited to, the implied
warranties of merchantability and fitness for a particular purpose are
disclaimed. In no event shall the copyright holder or contributors be liable for
any direct, indirect, incidental, special, exemplary, or consequential damages
(including, but not limited to, procurement of substitute goods or services;
loss of use, data, or profits; or business interruption) however caused and on
any theory of liability, whether in contract, strict liability, or tort
(including negligence or otherwise) arising in any way out of the use of this
software, even if advised of the possibility of such damage.

[archrc]: https://github.com/razor-x/archrc
[chezmoi]: https://www.chezmoi.io/
[pam_env.conf]: https://github.com/razor-x/archrc/blob/main/config/files/etc/security/pam_env.conf
