# FAQ

## General

### Will this break my keyboard shortcuts?

No. This only changes what happens when you press the Super key alone. All existing shortcuts that use Super as a modifier (Super+L for lock, Super+E for files, etc.) continue to work normally.

### Do I need to restart after installing?

Usually no. The gsettings changes take effect immediately. If they don't, restart GNOME Shell: press `Alt+F2`, type `r`, press Enter. Or log out and back in.

### Can I undo this?

Yes. Run `./scripts/setup/uninstall.sh` to restore **your original settings**: the values the first install recorded in `~/.config/ubuntu-super-mod-backup.conf` (reinstalls never overwrite that first backup). The script verifies the restore and removes the backup only afterwards.

### Does this work on Wayland?

Yes. gsettings changes work on both X11 and Wayland sessions.

### Does this work on non-Ubuntu GNOME distributions?

It should work on any distribution using GNOME Shell 42+ with Mutter compositor (Fedora, Arch, etc.). The gsettings keys are part of GNOME, not Ubuntu-specific.

## Troubleshooting

### The Super key still opens Activities after installing

Try restarting GNOME Shell (`Alt+F2` then `r`) or log out and back in. If it still doesn't work, verify the settings were applied:

```bash
gsettings get org.gnome.mutter overlay-key
# Should output: ''
```

### I get "No such schema" error

You're not running GNOME desktop. This tool only works with GNOME Shell and Mutter.

### The uninstall script says "No backup found"

The install script saves a backup to `~/.config/ubuntu-super-mod-backup.conf`. If that file is missing, unreadable, or does not record both settings, your originals are unknown. Uninstall resets those keys to GNOME defaults **only with your explicit consent**: answer the `y/N` prompt when run in a terminal, or pass `--defaults` (for example `./scripts/setup/uninstall.sh --defaults`). Without consent, and without a terminal, it refuses and changes nothing.

### Can I use a different keybinding instead of Ctrl+Super?

Yes. Edit `scripts/setup/install.sh` and change the `toggle-overview` line. For example, for `Super+Space`:

```bash
gsettings set org.gnome.shell.keybindings toggle-overview "['<Super>space']"
```
