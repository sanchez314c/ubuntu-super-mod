# Troubleshooting Guide

## Common Issues

### Changes Don't Take Effect

**Symptom:** Super key still triggers Activities after install

**Solutions:**

1. **Restart GNOME Shell:**
   - Press `Alt+F2`
   - Type `r`
   - Press Enter

2. **Log out and back in**

3. **Verify settings applied:**
   ```bash
   gsettings get org.gnome.mutter overlay-key
   # Should show: ''
   ```

### gsettings Command Not Found

**Symptom:** `bash: gsettings: command not found`

**Solution:** Install GNOME settings tools:
```bash
sudo apt install libglib2.0-bin
```

### Schema Not Found Error

**Symptom:** `No such schema 'org.gnome.mutter'`

**Cause:** Not running GNOME desktop

**Solution:** This tool only works on GNOME. Check your desktop:
```bash
echo $XDG_CURRENT_DESKTOP
# Should show: GNOME or ubuntu:GNOME
```

### Backup File Missing

**Symptom:** Uninstall can't find a usable backup

**What happens:** Your originals are unknown, so the script resets the affected keys to GNOME defaults only after explicit consent: answer the `y/N` prompt when run in a terminal, or re-run with `--defaults` (e.g. `./scripts/setup/uninstall.sh --defaults`). Without consent it exits and changes nothing.

**Manual reset (bypasses the backup):** The commands below do NOT go through the uninstall script: nothing is recorded for a later script-based restore, their raw output is not something the script can parse, and the script never updates or removes the backup file. Use them only if you accept that:
```bash
gsettings set org.gnome.mutter overlay-key 'Super_L'
gsettings reset org.gnome.shell.keybindings toggle-overview
```

### Activities Overview Completely Disabled

**Symptom:** Can't access Activities at all

**Check:** Verify Ctrl+Super works:
- Hold Ctrl and press Super key
- Activities should appear

**If not working:**
```bash
# Check current binding
gsettings get org.gnome.shell.keybindings toggle-overview

# Reset to include Ctrl+Super
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

## Restoring Defaults

**Warning:** these manual commands bypass the backup entirely: the uninstall script cannot parse their raw output, records nothing for a later restore, and leaves `~/.config/ubuntu-super-mod-backup.conf` untouched. If a backup exists, prefer `./scripts/setup/uninstall.sh`, which restores your actual recorded originals.

To completely restore GNOME defaults:

```bash
# Restore Super key overlay
gsettings set org.gnome.mutter overlay-key 'Super_L'

# Reset Activities keybinding
gsettings reset org.gnome.shell.keybindings toggle-overview

# Verify
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview
```

## Debug Information

Collect this information when reporting issues:

```bash
echo "=== System Info ==="
lsb_release -a
gnome-shell --version
echo $XDG_CURRENT_DESKTOP
echo $XDG_SESSION_TYPE

echo "=== Current Settings ==="
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview

echo "=== Backup File ==="
cat ~/.config/ubuntu-super-mod-backup.conf 2>/dev/null || echo "No backup found"
```
