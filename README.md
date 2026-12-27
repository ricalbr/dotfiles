# ![home](https://win98icons.alexmeub.com/icons/png/regedit-0.png) ~/.dotfiles

Dotfiles for Void Linux, tracked in a bare Git repository with `$HOME` as its work tree.

## Requirements

An SSH key [added to GitHub](https://github.com/settings/keys) (the Neovim submodule needs it too), and:

```bash
sudo xbps-install -Syu
sudo xbps-install -S git openssh curl zsh
```

## Installation

Run the steps in order, in one `bash` session.

**1. Clone**

```bash
cd ~
git clone --bare git@github.com:ricalbr/dotfiles.git "$HOME/.dotfiles"

dot() { git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" "$@"; }

dot config status.showUntrackedFiles no
dot config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
dot fetch origin
dot branch --set-upstream-to=origin/master master
```

**2. Back up conflicting files and check out**

Existing files that the repository tracks are moved to `~/.config-backup/<date>/`.

```bash
backup="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
dot ls-tree -rz --name-only HEAD | while IFS= read -r -d '' f; do
  if [ -e "$f" ] || [ -L "$f" ]; then
    mkdir -p "$backup/$(dirname "$f")" && mv "$f" "$backup/$f"
  fi
done
dot checkout
```

Continue only if the checkout succeeded.

**3. Submodules** (Neovim, zsh and mpv plugins)

```bash
dot submodule update --init --recursive --jobs 4
```

**4. Packages**

Install `uv` first, as shown in [`manual.md`](.config/packages/manual.md), then:

```bash
~/.local/bin/pkgs install              # add --hardware on the same laptop model
```

`manual.md` also covers pyenv (used by `.zshrc`), other applications, and services to enable.

**5. Finish**

```bash
fc-cache -f
~/.local/bin/install-virtualenv.sh
chsh -s "$(command -v zsh)"
```

Log out and back in.

## Daily use

`dot` is `git` for the dotfiles:

```bash
dot add ~/.config/foo/config
dot commit -m "(feat) add foo config"
dot push
```

| Alias | Action |
|---|---|
| `ds` | short status |
| `dfo` | fetch from origin |
| `dsu` | update all submodules to their latest commit |
| `dsn` | update Neovim only, and commit it |

New files are not shown by `ds` until you `dot add` them.

### Packages

The lists are in [`~/.config/packages`](.config/packages): `xbps.txt`, `xbps-hardware.txt`,
`flatpak.txt`, `npm.txt`, `uv.txt` and `cargo.txt`.

```bash
pkgs diff       # installed but not listed, or listed but not installed
pkgs install    # install what is missing; safe to re-run
pkgu            # alias of `pkgs update`: add newly installed packages to the lists
```

After installing something you want to keep, run `pkgu` and commit. New names go under `# Unsorted`
at the end of each list. Nothing is ever removed: delete a line yourself when you drop a package.
Names in `xbps-ignore.txt` are never added.

## Troubleshooting

**Restore a backed-up file**: `cp ~/.config-backup/<date>/<file> ~/<file>`

**`Permission denied (publickey)`**: check your key with `ssh -T git@github.com`, then repeat the step.

**Checkout reports files that would be overwritten**: repeat step 2 in the same session.
