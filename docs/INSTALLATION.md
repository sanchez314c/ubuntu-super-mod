# Installation Guide

## Requirements

- Ubuntu 22.04+ or any GNOME-based Linux distribution
- GNOME 42+
- Terminal access

## Quick Install

```bash
# Clone repository
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod

# Make scripts executable
chmod +x scripts/setup/*.sh

# Install
./scripts/setup/install.sh
```

## What the Install Does

1. **Backs up current settings** to `~/.config/ubuntu-super-mod-backup.conf`
2. **Disables Super key overlay**: `gsettings set org.gnome.mutter overlay-key ''`
3. **Binds Ctrl+Super to Activities**: `gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"`
4. **Verifies settings** were applied correctly

## Uninstallation

```bash
./scripts/setup/uninstall.sh
```

This restores the default GNOME behavior where Super key alone triggers Activities.

## Manual Installation

If you prefer to run the commands manually:

```bash
# Backup current settings
gsettings get org.gnome.mutter overlay-key > ~/.config/ubuntu-super-mod-backup.conf
gsettings get org.gnome.shell.keybindings toggle-overview >> ~/.config/ubuntu-super-mod-backup.conf

# Apply changes
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

## Verifying Installation

```bash
# Should show: ''
gsettings get org.gnome.mutter overlay-key

# Should show: ['<Ctrl>Super_L']
gsettings get org.gnome.shell.keybindings toggle-overview
```

## Applying Changes

Changes take effect immediately in most cases. If not:

1. Press `Alt+F2`, type `r`, press Enter (restarts GNOME Shell)
2. Or log out and back in
