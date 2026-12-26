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

This guide pairs common tasks with the tools I use and their Fish abbreviations.
In an interactive Fish shell, type an abbreviation and press Space to expand it.

### Finding and reading files

In a Git worktree, my Fish functions add `--hidden` to both `fd` and `rg`.
They still respect ignore rules.

- `f config` finds files and directories with `config` in their names (`fd`).
- `a config` searches file contents for `config` (`rg`).
  Use `a --files-with-matches config` to list just the filenames.
- `v README.md` opens the file in `bat` with syntax highlighting and Git changes.
- `c README.md` prints the file without decorations or a pager (`bat -pP`).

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
