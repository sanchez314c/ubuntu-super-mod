# Ubuntu Super Key Mod

Prevents accidental activation of GNOME Activities overview when palm-pressing the Super (Windows) key while typing. Rebinds the overview to `Ctrl+Super` instead.

## The Problem

The Super key alone triggers GNOME's Activities overview, which is annoying when you accidentally hit it with your palm while typing.

## The Solution

- Disables the Super key overlay trigger
- Rebinds Activities overview to `Ctrl+Super`

## Installation

```bash
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod
chmod +x scripts/setup/install.sh
./scripts/setup/install.sh
```

Or use the convenience entry point:

```bash
./run-source-linux.sh
```

## Uninstallation

Restores **your original settings** recorded by the first install (not hardcoded defaults):

```bash
./scripts/setup/uninstall.sh
```

Or:

```bash
./run-source-linux.sh --uninstall
```

### How restore works

- The **first** backup (`~/.config/ubuntu-super-mod-backup.conf`) is never overwritten: reinstalls keep your true originals.
- Uninstall restores exactly the backed-up values, verifies they applied, and only then removes the backup. On any failure the backup is kept recoverable and the script exits non-zero.
- Backups from older versions that recorded this mod's own values (instead of your originals), backups missing keys, unreadable, or malformed backups are never "restored" blindly: uninstall requires explicit consent before falling back to GNOME defaults. Pass `--defaults` (e.g. `./scripts/setup/uninstall.sh --defaults`) or answer the prompt when run in a terminal; without consent, and without a terminal, uninstall refuses and changes nothing.
- Backup contents are parsed strictly as `key=value` lines, never sourced or evaluated.

## Manual Commands

If you prefer to run the commands manually:

**Install (disable Super, bind Ctrl+Super):**
```bash
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

**Uninstall (resets to GNOME defaults; these manual commands bypass the backup):**
```bash
gsettings set org.gnome.mutter overlay-key 'Super_L'
gsettings reset org.gnome.shell.keybindings toggle-overview
```

## Compatibility

- Ubuntu 22.04+
- GNOME 42+
- Any GNOME-based distribution using Mutter

## Notes

- Changes take effect immediately (no restart required in most cases)
- If the change doesn't apply immediately, restart GNOME Shell with `Alt+F2` → type `r` → Enter
- Or log out and back in

## License

MIT License - Do whatever you want with it.
