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
**Output**: Backup file at `~/.config/ubuntu-super-mod-backup.conf` (written only on the first install; atomic, mode `600`); reinstalls keep the existing first backup
**Side effects**: Modifies two gsettings keys
**Exit code**: 0 on success, non-zero on failure (via `set -e`, including a failed verification step)

### uninstall.sh

**Input**: Reads backup from `~/.config/ubuntu-super-mod-backup.conf` (optional; parsed strictly as `key=value` lines, never sourced or evaluated)
**Output**: Removes the backup file only after a verified successful restore
**Side effects**: Restores the two gsettings keys to the exact backed-up values; keys the backup cannot confirm are reset to GNOME defaults, but only with explicit consent (`y/N` prompt on a terminal, or `--defaults`). Missing, unreadable, malformed, or poisoned (containing this mod's own values) backups are never "restored". Options: `--defaults`, `--help`/`-h`
**Exit code**: 0 on success; 1 on aborted consent prompt, non-interactive refusal without `--defaults`, failed verification, or unknown option (the backup is kept on any failure)
