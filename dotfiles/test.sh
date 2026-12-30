#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 1. Checking Zsh syntax ==="
zsh -n "$REPO_DIR/config/zshrc"
for f in "$REPO_DIR"/config/zshrc.*; do
    [ -e "$f" ] && zsh -n "$f"
done
echo "[OK] Zsh syntax valid"

echo "=== 2. Checking dry-run across profiles ==="
for profile in minimal developer server lab; do
    "$REPO_DIR/install.sh" --profile "$profile" --dry-run >/dev/null
    echo "[OK] Dry-run passed for profile: $profile"
done

echo "=== 3. Checking invalid profile rejection ==="
if "$REPO_DIR/install.sh" --profile nonexistent_profile --dry-run >/dev/null 2>&1; then
    echo "[FAIL] Invalid profile should exit non-zero" >&2
    exit 1
fi
echo "[OK] Invalid profile rejected cleanly"

echo "=== 4. Checking --config-only dry-run ==="
"$REPO_DIR/install.sh" --profile developer --config-only --dry-run >/dev/null
echo "[OK] --config-only dry-run passed"

echo "=== 5. Checking --status output ==="
"$REPO_DIR/install.sh" --status >/dev/null
echo "[OK] --status check passed"

echo "=== All checks passed ==="
