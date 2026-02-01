#!/bin/bash
#
# Ubuntu Super Key Mod - Uninstall Script
# Restores default GNOME Super key behavior
#

set -eo pipefail

echo "=================================="
echo "  Ubuntu Super Key Mod - Uninstall"
echo "=================================="
echo ""

BACKUP_FILE="$HOME/.config/ubuntu-super-mod-backup.conf"

# Check for backup
if [ -f "$BACKUP_FILE" ]; then
    echo "[1/3] Backup found, restoring GNOME defaults..."
else
    echo "[1/3] No backup found, restoring GNOME defaults..."
fi

# Restore Super key overlay
echo "[2/3] Restoring Super key overlay trigger..."
gsettings set org.gnome.mutter overlay-key 'Super_L'

# Reset toggle-overview to default
echo "[3/3] Resetting Activities overview keybinding..."
gsettings reset org.gnome.shell.keybindings toggle-overview

# Verify
OVERLAY=$(gsettings get org.gnome.mutter overlay-key)
TOGGLE=$(gsettings get org.gnome.shell.keybindings toggle-overview)

echo ""
echo "=================================="
echo "  Uninstallation Complete!"
echo "=================================="
echo ""
echo "Current settings:"
echo "  overlay-key:     $OVERLAY"
echo "  toggle-overview: $TOGGLE"
echo ""
echo "Super key alone: ENABLED (default behavior restored)"
echo ""

# Clean up backup
if [ -f "$BACKUP_FILE" ]; then
    rm "$BACKUP_FILE"
    echo "Backup file removed."
fi
echo ""
