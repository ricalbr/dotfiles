# Manual setup

What `pkgs install` does not cover. Commands marked *unconfirmed* need a source filled in.

## Before `pkgs install`

**uv** (needed for `uv.txt`), installed to `~/.local/bin`:

```bash
curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
```

## Command-line tools

**pyenv** (`.zshrc` calls it at startup), with the virtualenv plugin:

```bash
curl -fsSL https://pyenv.run | bash
export PATH="$HOME/.pyenv/bin:$PATH"
pyenv install 3.10 3.11 3.12
```

The virtualenvs `dev` and `marisabot` use 3.12: `pyenv virtualenv <3.12.x> dev`.

**Claude Code**:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

**rtk** ([source](https://github.com/rtk-ai/rtk)):

```bash
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh
```

## TeX Live

The `texlive-bin` package installs it under `/opt/texlive/<year>`. Log in again afterwards so
`PATH` is updated. Update packages with `tlmgr`; do not run the scripts in `/opt/texlive*-installer`.

## Applications from downloaded files

These have no remote to install from. Download the file, then:

| Application | Install | Source |
|---|---|---|
| DesignCraft | `flatpak install --user ./designcraft-*.flatpak` | *unconfirmed* |
| PDFCraft | `flatpak install --user ./pdfcraft-*.flatpak` | *unconfirmed* |
| SolidCraft | AppImage in `~/Applications` | *unconfirmed* |
| ArtCraft launcher | AppImage in `~/Applications` | *unconfirmed* |

## Services

Void uses runit. Enable each service once, after its package is installed:

```bash
for s in dbus elogind NetworkManager bluetoothd chronyd cronie cupsd sshd; do
  [ -d "/etc/sv/$s" ] && [ ! -e "/var/service/$s" ] && sudo ln -s "/etc/sv/$s" /var/service/
done
```

- Laptop only: `tlp`, `fprintd`.
- `sshd` accepts remote logins: leave it out if you don't need them.
- Enable `gdm` last, since it starts the graphical login immediately.
