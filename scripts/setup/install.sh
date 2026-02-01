#!/bin/bash
#
# Ubuntu Super Key Mod - Install Script
# Disables Super key overlay, binds Activities to Ctrl+Super
#

set -eo pipefail

echo "=================================="
echo "  Ubuntu Super Key Mod - Install"
echo "=================================="
echo ""

# Backup current settings
echo "[1/4] Backing up current settings..."
BACKUP_FILE="$HOME/.config/ubuntu-super-mod-backup.conf"
mkdir -p "$HOME/.config"
{
    echo "# Ubuntu Super Key Mod - Backup"
    echo "# Created: $(date)"
    echo "overlay-key=$(gsettings get org.gnome.mutter overlay-key)"
    echo "toggle-overview=$(gsettings get org.gnome.shell.keybindings toggle-overview)"
} > "$BACKUP_FILE"
echo "    Backup saved to: $BACKUP_FILE"

# Disable Super key overlay
echo "[2/4] Disabling Super key overlay trigger..."
gsettings set org.gnome.mutter overlay-key ''

# Bind Ctrl+Super to Activities overview
echo "[3/4] Binding Ctrl+Super to Activities overview..."
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"

# Verify
echo "[4/4] Verifying settings..."
OVERLAY=$(gsettings get org.gnome.mutter overlay-key)
TOGGLE=$(gsettings get org.gnome.shell.keybindings toggle-overview)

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
echo "To undo, run: ./uninstall.sh"
echo ""
