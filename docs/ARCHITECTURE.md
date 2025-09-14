# Architecture

## System Overview

Ubuntu Super Key Mod is a simple bash utility with two scripts that modify GNOME desktop settings. There is no daemon, service, or background process.

```
User runs install.sh
        |
        v
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
        |
        v
Backup saved to ~/.config/ubuntu-super-mod-backup.conf
        |
        v
Done (no running process)
```

## Components

### scripts/setup/install.sh

1. Backs up current `overlay-key` and `toggle-overview` settings
2. Disables Super key overlay by setting `overlay-key` to empty string
3. Binds `Ctrl+Super_L` to toggle Activities overview
4. Verifies settings were applied

### scripts/setup/uninstall.sh

1. Checks for backup file at `~/.config/ubuntu-super-mod-backup.conf`
2. Restores `overlay-key` to `Super_L` (GNOME default)
3. Resets `toggle-overview` to GNOME default
4. Removes backup file

### Convenience Wrappers

- `scripts/run-install.sh` - Calls `setup/install.sh`
- `scripts/run-uninstall.sh` - Calls `setup/uninstall.sh`
- `run-source-linux.sh` - Root-level convenience entry point

## Data Flow

```
install.sh --> gsettings (dconf) --> GNOME Mutter/Shell
                  |
                  v
          ~/.config/ubuntu-super-mod-backup.conf (backup)
```

## Dependencies

- `bash` - Script execution
- `gsettings` - GNOME settings CLI (part of glib2, pre-installed on all GNOME systems)
- GNOME Mutter (compositor) - Reads `overlay-key` setting
- GNOME Shell - Reads `toggle-overview` keybinding

No external packages or installations required.
