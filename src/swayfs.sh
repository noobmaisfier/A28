#!/usr/bin/env bash
# A28 - sway compositor (swayfs fork, internal GLES2 effects).
# Arch: installs from the [noobmaisfier] pacman repository (fallback: upstream installer).
# Debian: upstream installer (meson build + pinned wlroots). Skip if already present.
# Branch: SWAYFS_BRANCH (default main, passed to the fallback installer).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
. "$SCRIPT_DIR/lib.sh"

if [[ "${ID86_SWAYFS:-1}" != 1 ]]; then
    echo "    (-) swayfs not requested (ID86_SWAYFS=$ID86_SWAYFS), skipping"
    exit 0
fi

if sway --version 2>/dev/null | grep -qi "swayfs" || \
   { command -v pacman >/dev/null 2>&1 && pacman -Qq swayfs >/dev/null 2>&1; }; then
    echo "    swayfs already present ($(sway --version))"
    exit 0
fi

echo "==> Installing swayfs (fork sway)..."
if [[ "$ID86_DISTRO" == arch ]] && ensure_noobmaisfier_repo; then
    if sudo pacman -Syu --needed --noconfirm swayfs; then
        exit 0
    fi
    echo "    [!] pacman install failed, falling back to upstream installer"
fi

export SWAYFS_BRANCH="${SWAYFS_BRANCH:-main}"
curl -fsSL "https://raw.githubusercontent.com/noobmaisfier/swayfs/refs/heads/$SWAYFS_BRANCH/packaging/aur/install.sh" | sh
