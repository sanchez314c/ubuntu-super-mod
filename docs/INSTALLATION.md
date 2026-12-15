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

1. **Backs up current settings** to `~/.config/ubuntu-super-mod-backup.conf` (first install only; reinstalls keep the existing first backup)
2. **Disables Super key overlay**: `gsettings set org.gnome.mutter overlay-key ''`
3. **Binds Ctrl+Super to Activities**: `gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"`
4. **Verifies settings** were applied correctly

## Uninstallation

```bash
./scripts/setup/uninstall.sh
```

This restores **your original settings** (the values recorded by the first install, not hardcoded defaults), verifies them, and removes the backup only after a successful restore. If the backup is missing, incomplete, or unusable (including legacy backups that captured this mod's own values), the unknown keys are reset to GNOME defaults only after you confirm: answer the `y/N` prompt in a terminal, or pass `--defaults` (e.g. `./scripts/setup/uninstall.sh --defaults`). Without consent the script changes nothing.

## Manual Installation

If you prefer to run the commands manually:

**Warning: manual commands bypass the script's backup logic.** The uninstall script parses the backup file strictly as `overlay-key=<value>` and `toggle-overview=<value>` lines. It can never parse raw `gsettings get` output (lines such as `''` or `['<Super>s']`): redirecting it straight into the backup file produces exactly that unusable content, and `>` also destroys any existing first backup. Create a manual backup only if the file does not already exist, and only in the exact format below:

```bash
# Back up current settings (ONLY if ~/.config/ubuntu-super-mod-backup.conf
# does not exist yet; the first backup must never be overwritten)
if [ ! -f ~/.config/ubuntu-super-mod-backup.conf ]; then
    {
        echo "overlay-key=$(gsettings get org.gnome.mutter overlay-key)"
        echo "toggle-overview=$(gsettings get org.gnome.shell.keybindings toggle-overview)"
    } > ~/.config/ubuntu-super-mod-backup.conf
fi

# Apply changes
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

Prefer `./scripts/setup/install.sh`, which writes the backup atomically with `chmod 600` and never overwrites an existing one.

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
