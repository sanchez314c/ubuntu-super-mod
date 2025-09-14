# API Reference

## gsettings Keys

Ubuntu Super Key Mod modifies two GNOME settings:

### org.gnome.mutter overlay-key

Controls which key triggers the Activities overview on press/release.

| Value | Behavior |
|-------|----------|
| `'Super_L'` | Super key triggers Activities (GNOME default) |
| `''` | Super key does nothing (our setting) |

```bash
# Read current value
gsettings get org.gnome.mutter overlay-key

# Set value
gsettings set org.gnome.mutter overlay-key ''
```

### org.gnome.shell.keybindings toggle-overview

Controls the keyboard shortcut that toggles the Activities overview.

| Value | Behavior |
|-------|----------|
| `['<Super>s']` | GNOME default |
| `['<Ctrl>Super_L']` | Our setting (Ctrl+Super) |

```bash
# Read current value
gsettings get org.gnome.shell.keybindings toggle-overview

# Set value
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"

# Reset to default
gsettings reset org.gnome.shell.keybindings toggle-overview
```

## Scripts

### install.sh

**Input**: None
**Output**: Backup file at `~/.config/ubuntu-super-mod-backup.conf`
**Side effects**: Modifies two gsettings keys
**Exit code**: 0 on success, non-zero on failure (via `set -e`)

### uninstall.sh

**Input**: Reads backup from `~/.config/ubuntu-super-mod-backup.conf` (optional)
**Output**: Removes backup file
**Side effects**: Restores two gsettings keys to defaults
**Exit code**: 0 on success, non-zero on failure (via `set -e`)
