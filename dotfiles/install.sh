#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
CONFIG_ONLY=false
SHOW_STATUS=false
PROFILE="developer"

# Argument parsing (--dry-run, --profile)
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --config-only)
            CONFIG_ONLY=true
            shift
            ;;
        --status)
            SHOW_STATUS=true
            shift
            ;;
        --profile)
            PROFILE="${2:-developer}"
            shift 2
            ;;
        *)
            echo "[WARN] Unknown option: $1"
            shift
            ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$SHOW_STATUS" = true ]; then
    echo "=== Kali Dotfiles Status ==="
    if [ -f "$HOME/.dotfiles_profile" ]; then
        cat "$HOME/.dotfiles_profile"
    else
        echo "Active profile: not set (~/.dotfiles_profile missing)"
    fi
    echo "Available profiles:"
    for conf in "$SCRIPT_DIR"/profiles/*.conf; do
        [ -e "$conf" ] || continue
        name="$(basename "$conf" .conf)"
        echo "  - $name"
    done
    exit 0
fi

PROFILE_FILE="$SCRIPT_DIR/profiles/${PROFILE}.conf"
if [ ! -f "$PROFILE_FILE" ]; then
    echo "[ERROR] Unknown profile: $PROFILE" >&2
    exit 1
fi
# shellcheck source=/dev/null
source "$PROFILE_FILE"

# Run as root directly (Docker), or use sudo for normal users (Kali VM)
run_privileged() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        echo "[ERROR] Not root and sudo is not installed."
        exit 1
    fi
}

echo "=== Kali Dotfiles Setup Starting (Profile: $PROFILE | Dry-Run: $DRY_RUN) ==="

# 1. Backup folder & pazhaya .zshrc backup
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
if [ -f "$HOME/.zshrc" ] || [ -L "$HOME/.zshrc" ]; then
    if [ "$DRY_RUN" = true ]; then
        echo "[DRY-RUN] Would backup $HOME/.zshrc -> $BACKUP_DIR/.zshrc"
    else
        mkdir -p "$BACKUP_DIR"
        cp -a "$HOME/.zshrc" "$BACKUP_DIR/.zshrc"
        echo "[OK] Pazhaya .zshrc backup eduthaachu -> $BACKUP_DIR/.zshrc"
    fi
fi

# 2. Tools check panni, illana mattum install pannum
UPDATED=false
if [ "$CONFIG_ONLY" = true ]; then
    echo "[SKIP] Package installation skipped (--config-only)"
else
for tool in "${PACKAGES[@]}"; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "[SKIP] $tool already installed."
    else
        if [ "$DRY_RUN" = true ]; then
            echo "[DRY-RUN] Would install $tool"
        else
            if [ "$UPDATED" = false ]; then
                echo "[UPDATE] Updating package lists..."
                run_privileged apt-get update -qq
                UPDATED=true
            fi
            echo "[INSTALL] Installing $tool..."
            run_privileged apt-get install -y "$tool"
        fi
    fi
done
fi

# 3. Symlink (shortcut) create pannum
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Would symlink $HOME/.zshrc -> $HOME/dotfiles/config/zshrc"
else
    ln -sf "$HOME/dotfiles/config/zshrc" "$HOME/.zshrc"
    echo "[OK] Symlink created: ~/.zshrc -> ~/dotfiles/config/zshrc"

# 4. Persist active profile for new shell sessions
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Would write export DOTFILES_PROFILE=\"$PROFILE\" -> $HOME/.dotfiles_profile"
else
    printf 'export DOTFILES_PROFILE="%s"\n' "$PROFILE" > "$HOME/.dotfiles_profile"
    echo "[OK] Saved active profile to ~/.dotfiles_profile ($PROFILE)"
fi
fi

echo "=== Done! Setup Finished Successfully ==="
