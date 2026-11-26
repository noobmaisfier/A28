# A28

Light, fast, focused.
A minimal Sway rice for Arch Linux and Debian.

## Screenshots

![A28 demo](screenshots/demo.webp)

<details>
<summary>All screenshots</summary>

| | |
|---|---|
| **Desktop**<br>![Desktop](screenshots/desktop.webp) | **Terminal**<br>![Terminal](screenshots/terminal.webp) |
| **Launcher**<br>![Launcher](screenshots/launcher.webp) | **Control center**<br>![Control center](screenshots/control-center.webp) |
| **Window switcher**<br>![Window switcher](screenshots/window-switcher.webp) | **Clipboard**<br>![Clipboard](screenshots/clipboard.webp) |
| **Lockscreen**<br>![Lockscreen](screenshots/lockscreen.webp) | |

</details>

## Installation

```bash
curl -fsSL https://github.com/noobmaisfier/A28/archive/refs/heads/main.tar.gz | tar xz -C /tmp \
  && cd /tmp/A28-main && chmod +x setup.sh && ./setup.sh
```

During the installation, up to four questions are asked:

- **swayfs**: should it be installed? If another sway compositor is already
  present, it offers to replace it — no by default.
  (swayfs is a fork I maintain, aiming to be lighter and more minimal.)

- **Neovim**: should the rice config be installed? If `~/.config/nvim` already
  exists, it offers to keep it — no by default.

- **Kumi shell** and, on Debian, **awww** (wallpaper daemon): use a
  **prebuilt binary**, **compile from source**, or **skip**. Binary is the
  default; if the release is unreachable, the installer falls back to
  compiling automatically. On Arch, awww comes from pacman, so no question.

To script the answers:

```bash
ID86_SWAYFS=1|0 ID86_NVIM=1|0 \
ID86_SHELL=binary|source|skip ID86_AWWW=binary|source|skip ./setup.sh
```

## What gets installed

| Program | Role |
|---|---|
| **Kumi** | shell built on Kumizo: bar, launcher, control center, notifications, clipboard, lockscreen |
| **SwayFS** | Wayland compositor (fork of Sway, optional during install) |
| **foot** | terminal |
| **yazi** / **Thunar** | TUI / graphical file managers |
| **Neovim** / **Vim** | editors, with the rice config (nvim optional) |
| **zsh** + oh-my-zsh | shell and prompt config |
| **fzf, bat, eza, fd, ripgrep, zoxide, jq** | daily CLI tools |
| **awww** + **grim/slurp** | wallpapers / slideshow + screenshots |
| **iwgtk** | Wi-Fi GUI for iwd |

`me.sh` adds the author's personal apps (Telegram, mpv, Docker, etc.).

## Prebuilt binaries

`shell` and `awww` would otherwise need a full Rust toolchain. The
[`binaries` workflow](.github/workflows/binaries.yml) builds them on every
change to `dotfiles/share/shell/` and publishes the assets to the rolling
release [`binaries-latest`](https://github.com/noobmaisfier/A28/releases/tag/binaries-latest):

| asset | contents |
|---|---|
| `kumi-linux-x86_64.tar.gz`, `kumi-linux-aarch64.tar.gz` | `kumi`, `kumi-lockscreen`, `kumizo` |
| `awww-linux-x86_64.tar.gz`, `awww-linux-aarch64.tar.gz` | `awww`, `awww-daemon` |
| `SHA256SUMS` | checksums, verified by the installer |

The installer checks the checksum before extracting and refuses an asset that
is not listed in `SHA256SUMS`. To pin a specific release (or use a mirror):

```bash
A28_BIN_TAG=<tag> ./setup.sh
A28_BIN_BASE=https://mirror.example/a28 ./setup.sh
```

On Arch Linux, **swayfs** and **kumi** are also hosted in the shared
[`noobmaisfier/repo`](https://github.com/noobmaisfier/repo) pacman repository
(configured automatically on Arch by `setup.sh`). On Debian, swayfs links
against pinned `wlroots` and installs to `/usr/local`, so it is built from
source via `meson` (or skipped) — plan for a long build on small VPSes.

## `setup.sh` or `me.sh`?

`setup.sh` installs the base rice: packages, AUR, Rust, Node, swayfs, awww,
dotfiles, the shell, zsh, fonts, themes, Bluetooth and iwd. At the end,
`postinstall.sh` finishes the parts that need a live session: vim plugins,
nvim plugins + Mason, sway reload, XDG directories.

`me.sh` is `setup.sh` plus my personal stuff. It is not run by default.

Existing configs are backed up to `~/.backup-A28/<date>`.

`~/.zshrc` always ends up as the versioned `dotfiles/.zshrc`: oh-my-zsh is
installed with `--keep-zshrc` and the `zsh` module runs before `dotfiles`, so
the OMZ template can never overwrite it. If a previous install left OMZ's
default config in place, the rice one is in `~/.zshrc.pre-oh-my-zsh`.

## Themes

The default theme is **mocha**. To switch:

```bash
change-theme mocha
change-theme list
change-theme toggle
```

`Super+Shift+t` also opens the shell's theme picker.

Available themes: `mocha`, `flexoki-light`, `aurora`, `github-light`, `nord`,
`tokyo-night`, `gruvbox-dark`.

`change-theme` updates sway, foot, yazi, vim, nvim, GTK, the wallpaper, fzf and
herdr. Running foot instances reload their colors live (SIGUSR1); font,
padding and keybind changes still need a restart.

## Limitations

Theme switching is not fully live yet: some already-open programs must be
restarted for the new theme to apply.

## Customizing the shell

The shell lives in its own repository,
[kumi](https://github.com/noobmaisfier/kumi), built on the
[kumizo](https://github.com/noobmaisfier/kumizo) SDK. `setup.sh` clones it
into `~/.local/share/shell/kumi` (preserving local edits if it is already a
git checkout) and on Arch installs prebuilt binaries from `[noobmaisfier]`.

Install from source rather than binaries if you plan to edit it directly:
`ID86_SHELL=source ./setup.sh` (the binary mode does not need cargo).

To modify or extend kumi, see the upstream docs:
- [kumi README](https://github.com/noobmaisfier/kumi#readme)
- [kumizo Guide](https://github.com/noobmaisfier/kumizo/blob/main/docs/GUIDE.md)
- [kumizo API](https://github.com/noobmaisfier/kumizo/blob/main/docs/API.md)

After editing the source, rebuild and restart the shell:

```bash
~/.local/share/shell/update               # build + install + restart
~/.local/share/shell/update --no-restart  # build only
```

The palettes live in `kumi/src/theme.rs` and the windows are declared in
`kumi/src/main.rs`; each widget lives in its own module (`bar.rs`,
`launcher.rs`, …). To change theme without rebuilding, use `change-theme` or
the shell's picker (`Super+Shift+t`); the choice is saved in
`~/.config/kumi/theme`.

## Secrets

API keys are not in the repository. They live in
`~/.config/A28/secrets.sh`, loaded by `.zshrc`:

```bash
[ -f "$HOME/.config/A28/secrets.sh" ] && . "$HOME/.config/A28/secrets.sh"
```

The repository is public: never commit a key. `.gitignore` excludes
`secrets.sh` and `*.env`.

## Keybindings

### Most used

| Shortcut | Action |
|---|---|
| `Super+Return` | Open terminal |
| `Super+q` | Kill focused window |
| `Super+a` | Launcher |
| `Super+w` | Window switcher/tasks |
| `Super+c` | Control center |
| `Super+d` | Notifications |
| `Super+v` | Clipboard |
| `Super+b` | Toggle bar |
| `Super+e` | Emoji picker |
| `Super+u` | Focus / Todo / Kanban |
| `Super+x` | Power menu |
| `Super+n` | Network manager (iwgtk) |
| `Super+f` | Toggle fullscreen |
| `Super+space` | Toggle floating |
| `Super+Shift+l` | Lock screen |
| `Super+Shift+s` | Screenshot (selection) |
| `Print` | Screenshot (full) |
| `Super+p` / `Super+Shift+p` | Next / previous wallpaper |
| `Super+Shift+t` | Theme picker |
| `Super+Shift+e` | Exit Sway |

Media keys go through MPRIS (`playerctl play-pause`, for example).

All keybindings are defined in [`dotfiles/sway/bindings.conf`](dotfiles/sway/bindings.conf).

## Links

- Shell: [`kumi`](https://github.com/noobmaisfier/kumi) (`kumi`, `kumizo`,
  `kumi-lockscreen`), installed from `[noobmaisfier]` on Arch or cloned into
  `~/.local/share/shell/kumi` and built into `~/.local/bin`.
