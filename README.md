# User Land Configuration

My user land configuration managed with [chezmoi].

## Requirements

These dotfiles are designed to work on Arch Linux with the packages defined
by my [Arch Linux Configuration][archrc] and [XDG user environment variables][pam_env.conf].

## RTFM

```console
man dotfiles
```

<!-- begin man page -->

### Description

TODO

### Tools

bat (1)
: A cat clone with syntax highlighting and Git integration.
<https://github.com/sharkdp/bat>

<!-- end man page -->

## Daily operations

### Update to the latest version

```console
dotupg
```

### Interactively set the location and time zone

```text
$ set-location
```

### Change to the source directory

> [!IMPORTANT]
> When removing source files that are not under an `exact_` path,
> add the removed files to `.chezmoiremove`.

```console
dotfiles
```

#### Apply changes

```console
just apply
```

#### Watch for and apply changes

```console
just watch
```

#### Switch themes

In Fish, select a preset:

```fish
theme kanagawa
theme gruvbox-material
theme catppuccin
```

Catppuccin is the default.
Kanagawa and Gruvbox Material coordinate Neovim and Kitty;
other apps use their configured fallback themes.
Kitty reloads immediately; restart Neovim to pick up the selection.
The Neovim colorscheme picker (`<Leader>tT`) previews themes without changing the preset.

Use `theme light` or `theme dark` to switch the color scheme,
and `theme --reset` to restore the defaults.

#### Reset state and reapply

```console
just reset
```

## Bootstrap a new machine

Initialize chezmoi

```console
chezmoi init --apply --source ~/config/dotfiles razor-x
```

Restart the machine

```console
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

```console
gh auth login --insecure-storage --git-protocol ssh --scopes workflow
```

#### Option B: Use a trusted device

> [!TIP]
> Since chezmoi has already installed the `~/.ssh/authorized_keys` file,
> you can use an authorized device that is already logged into GitHub
> to upload the public key.

On the trusted device, copy the public key from the new machine and add it to GitHub.

```console
scp new-host:.ssh/id_ed25519.pub .
gh ssh-key add id_ed25519.pub
rm id_ed25519.pub
```

### Switch repository remotes to SSH

After adding the public key to GitHub, run this on the new machine.
If GitHub accepts the key, `repository-sync` switches the managed repositories to SSH.

```console
repository-sync
```

### Import GPG key

Copy the ASCII armored private key over to the new machine

```console
gpg --export-secret-keys --armor <email_address> > private.key
scp private.key new-machine:
rm private.key
```

On the new machine, import the key

```console
cd ~/ &&
  gpg --import private.key &&
  rm private.key
```

Then trust the key

```console
$ gpg --edit-key <email_address>
gpg> trust
Your decision? 5 (Ultimate trust)
Do you really want to set this key to ultimate trust? (y/N) y
gpg> quit
```

Reapply the dotfiles

```console
chezmoi apply
```

### Add an SSH passphrase

After a new system is setup it may still have an SSH key without a passphrase.
Add a passphrase

```console
ssh-keygen -p -f ~/.ssh/id_ed25519
```

### Login to Atuin

Set the Atuin sync address

```console
set --export ATUIN_SYNC_ADDRESS https://atuin.example.com
```

Enable Atuin sync by logging in with your password and encryption key

```console
chezmoi apply &&
  atuin login --username $USER &&
  atuin sync
```

### Add a GitHub packages token

Create and copy a
[new personal access token (classic)](https://github.com/settings/tokens/new)
with `read:packages` scope and name `<Hostname> Packages`

```console
set --export GITHUB_PACKAGES_TOKEN (fish_clipboard_paste) \
    && chezmoi apply
```

### Reboot

Reboot the machine

```console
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
