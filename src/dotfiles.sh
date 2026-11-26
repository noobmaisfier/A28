#!/usr/bin/env bash
# A28 - dotfiles installation from the versioned files.
# Target: Arch Linux + systemd + sway (mocha by default).
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/../dotfiles" && pwd)"
BACKUP_DIR="$HOME/.backup-A28/$(date +%Y%m%d%H%M%S)"

echo "==> Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"

# Root files in $HOME
for dotfile in .bashrc .vimrc .zshrc .aliases.sh; do
    if [[ -f "$DOTFILES_DIR/$dotfile" ]]; then
        if [[ -e "$HOME/$dotfile" ]]; then
            cp -a "$HOME/$dotfile" "$BACKUP_DIR/"
        fi
        cp "$DOTFILES_DIR/$dotfile" "$HOME/$dotfile"
    fi
done

# Full .vim directory (faithful backup, no merge)
if [[ -d "$DOTFILES_DIR/.vim" ]]; then
    if [[ -e "$HOME/.vim" ]]; then
        rm -rf "$BACKUP_DIR/.vim"
        cp -a "$HOME/.vim" "$BACKUP_DIR/.vim"
    fi
    mkdir -p "$HOME/.vim"
    cp -r "$DOTFILES_DIR/.vim/"* "$HOME/.vim/"
fi

# ~/.config configs (nvim optional: see ID86_NVIM in setup.sh)
config_items=(fontconfig foot sway yazi fastfetch gtk-3.0 gtk-4.0)
[[ "${ID86_NVIM:-0}" == 1 ]] && config_items+=(nvim)
for item in "${config_items[@]}"; do
    target="$HOME/.config/$item"
    if [[ -e "$target" || -L "$target" ]]; then
        rm -rf "$BACKUP_DIR/$item"
        cp -a "$target" "$BACKUP_DIR/$item"
        rm -rf "$target"
    fi
    if [[ -e "$DOTFILES_DIR/$item" ]]; then
        mkdir -p "$HOME/.config"
        cp -r "$DOTFILES_DIR/$item" "$target"
    fi
done

# mimeapps (with backup)
if [[ -f "$DOTFILES_DIR/mimeapps.list" ]]; then
    if [[ -e "$HOME/.config/mimeapps.list" ]]; then
        cp -a "$HOME/.config/mimeapps.list" "$BACKUP_DIR/"
    fi
    cp "$DOTFILES_DIR/mimeapps.list" "$HOME/.config/mimeapps.list"
fi

if [[ -d "$DOTFILES_DIR/bin" ]]; then
    mkdir -p "$HOME/.local/bin"
    # old change-theme/ directory (6 set-*.sh) -> replaced by the single binary
    rm -rf "$HOME/.local/bin/change-theme"
    cp -r "$DOTFILES_DIR/bin/"* "$HOME/.local/bin/"
fi

# ~/.local/share/shell: build/update helpers + Kumi source cloned from
# https://github.com/noobmaisfier/kumi into ~/.local/share/shell/kumi.
# Existing un-gitified copies are backed up once; an existing git clone with
# local edits is left untouched.
if [[ -d "$DOTFILES_DIR/share/shell" ]]; then
    shell_hash() {
        (cd "$1" && find . -path ./target -prune -o -path ./.git -prune -o \
            -type f ! -name .source-hash ! -name .needs-build -print0 \
            | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -d' ' -f1)
    }

    shell_target="$HOME/.local/share/shell"
    kumi_dir="$shell_target/kumi"
    old_hash=""
    installed_hash=""
    [[ -f "$shell_target/.source-hash" ]] && old_hash="$(<"$shell_target/.source-hash")"
    [[ -e "$kumi_dir" ]] && installed_hash="$(shell_hash "$kumi_dir")"

    mkdir -p "$shell_target"
    for f in build update README.md; do
        [[ -e "$DOTFILES_DIR/share/shell/$f" ]] && cp -f "$DOTFILES_DIR/share/shell/$f" "$shell_target/$f"
    done
    chmod +x "$shell_target/build" "$shell_target/update" 2>/dev/null || true

    if [[ -d "$kumi_dir/.git" ]]; then
        if [[ -z "$(git -C "$kumi_dir" status --porcelain 2>/dev/null)" ]]; then
            git -C "$kumi_dir" pull --ff-only >/dev/null 2>&1 || true
        else
            echo "    [!] $kumi_dir has local edits, keeping existing checkout"
        fi
    else
        if [[ -e "$kumi_dir" ]]; then
            rm -rf "$BACKUP_DIR/share-shell"
            mkdir -p "$BACKUP_DIR/share-shell"
            (cd "$kumi_dir" && tar --exclude=.git --exclude=target -cf - .) \
                | (cd "$BACKUP_DIR/share-shell" && tar xf -)
            rm -rf "$kumi_dir"
        fi
        git clone --depth 1 https://github.com/noobmaisfier/kumi.git "$kumi_dir" \
            || echo "    [!] could not clone https://github.com/noobmaisfier/kumi.git"
    fi

    if [[ -d "$kumi_dir" ]]; then
        new_hash="$(shell_hash "$kumi_dir")"
        printf '%s\n' "$new_hash" > "$shell_target/.source-hash"
        if [[ "$installed_hash" != "$old_hash" || "$new_hash" != "$old_hash" ]]; then
            touch "$shell_target/.needs-build"
        fi
    fi
fi

# systemd user units (awww slideshow)
if [[ -d "$DOTFILES_DIR/systemd/user" ]]; then
    mkdir -p "$HOME/.config/systemd/user"
    cp "$DOTFILES_DIR/systemd/user/"* "$HOME/.config/systemd/user/"
    systemctl --user daemon-reload 2>/dev/null || true
    systemctl --user enable --now awww-cycle.timer 2>/dev/null || true
    # Fallback outside a session (no user bus): enable via direct symlink
    mkdir -p "$HOME/.config/systemd/user/timers.target.wants"
    ln -sf "../awww-cycle.timer" "$HOME/.config/systemd/user/timers.target.wants/awww-cycle.timer"
fi

if [[ -d "$DOTFILES_DIR/.wallpaper" ]]; then
    mkdir -p "$HOME/.wallpaper"
    cp -r "$DOTFILES_DIR/.wallpaper/"* "$HOME/.wallpaper/"
fi

# Crafted GTK themes (D86-*, versioned) -> ~/.themes
if [[ -d "$DOTFILES_DIR/gtk-themes" ]]; then
    mkdir -p "$HOME/.themes"
    cp -a "$DOTFILES_DIR/gtk-themes/"* "$HOME/.themes/"
fi

echo "==> Dotfiles installed (backup at $BACKUP_DIR)"
echo "==> Remember: ./postinstall.sh (vim plugins, reloads, XDG dirs)"
