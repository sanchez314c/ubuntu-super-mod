#!/bin/bash
#
# Ubuntu Super Key Mod - Install Script
# Disables Super key overlay, binds Activities to Ctrl+Super
#
# The FIRST backup is never overwritten: it holds the user's original
# per-user settings and is the only source for a faithful uninstall.
# Backup file contents are never sourced or evaluated; they are only
# written here and parsed strictly by uninstall.sh.

set -eo pipefail

BACKUP_FILE="$HOME/.config/ubuntu-super-mod-backup.conf"
MOD_OVERLAY_VALUE=''
MOD_TOGGLE_VALUE="['<Ctrl>Super_L']"

echo "=================================="
echo "  Ubuntu Super Key Mod - Install"
echo "=================================="
echo ""

# [1/4] Back up current settings (first backup wins)
echo "[1/4] Backing up current settings..."
mkdir -p "$HOME/.config"
if [ -f "$BACKUP_FILE" ]; then
    echo "    Existing backup found: $BACKUP_FILE"
    echo "    Keeping the FIRST backup (originals stay available for uninstall)."
    # Detect a legacy artifact: backups written by pre-fix reinstalls can
    # contain this mod's own values instead of the user's originals.
    LEGACY_OVERLAY="$(grep -m1 '^overlay-key=' "$BACKUP_FILE" || true)"
    LEGACY_TOGGLE="$(grep -m1 '^toggle-overview=' "$BACKUP_FILE" || true)"
    if [ "${LEGACY_OVERLAY#overlay-key=}" = "''" ] \
        && [ "${LEGACY_TOGGLE#toggle-overview=}" = "['<Ctrl>Super_L']" ]; then
        echo "    WARNING: this backup contains the mod's own values, not your"
        echo "    originals; uninstall will offer GNOME defaults instead."
    fi
else
    echo "    No existing backup; capturing current settings..."
    CUR_OVERLAY="$(gsettings get org.gnome.mutter overlay-key)"
    CUR_TOGGLE="$(gsettings get org.gnome.shell.keybindings toggle-overview)"
    BACKUP_TMP="$BACKUP_FILE.tmp.$$"
    {
        echo "# Ubuntu Super Key Mod - Backup"
        echo "# Created: $(date)"
        echo "overlay-key=$CUR_OVERLAY"
        echo "toggle-overview=$CUR_TOGGLE"
    } > "$BACKUP_TMP"
    mv "$BACKUP_TMP" "$BACKUP_FILE"
    chmod 600 "$BACKUP_FILE"
    echo "    Backup saved to: $BACKUP_FILE"
fi

# Disable Super key overlay
echo "[2/4] Disabling Super key overlay trigger..."
gsettings set org.gnome.mutter overlay-key "$MOD_OVERLAY_VALUE"

# Bind Ctrl+Super to Activities overview
echo "[3/4] Binding Ctrl+Super to Activities overview..."
gsettings set org.gnome.shell.keybindings toggle-overview "$MOD_TOGGLE_VALUE"

# Verify: never claim success if the setters did not apply
echo "[4/4] Verifying settings..."
OVERLAY="$(gsettings get org.gnome.mutter overlay-key)"
TOGGLE="$(gsettings get org.gnome.shell.keybindings toggle-overview)"

if [ "$OVERLAY" != "''" ] || [ "$TOGGLE" != "$MOD_TOGGLE_VALUE" ]; then
    echo ""
    echo "VERIFICATION FAILED: the settings did not apply."
    echo "  overlay-key:     $OVERLAY (expected '')"
    echo "  toggle-overview: $TOGGLE (expected $MOD_TOGGLE_VALUE)"
    echo ""
    echo "Install NOT completed. The backup has been kept at:"
    echo "  $BACKUP_FILE"
    exit 1
fi

echo ""
echo "=================================="
echo "  Installation Complete!"
echo "=================================="
echo ""
echo "Current settings:"
echo "  overlay-key:     $OVERLAY (should be '')"
echo "  toggle-overview: $TOGGLE"
echo ""
echo "Super key alone: DISABLED"
echo "Ctrl+Super:      Opens Activities overview"
echo ""
echo "To undo, run: $(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/uninstall.sh"
echo ""
