# Architecture

## System Overview

Ubuntu Super Key Mod is a simple bash utility with two scripts that modify GNOME desktop settings. There is no daemon, service, or background process.

```
User runs install.sh
        |
        v
Backup current settings to ~/.config/ubuntu-super-mod-backup.conf
(first backup wins; reinstalls keep the existing backup)
        |
        v
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
        |
        v
Settings verified; done (no running process)
```

## Components

### scripts/setup/install.sh

1. Backs up current `overlay-key` and `toggle-overview` settings
2. Disables Super key overlay by setting `overlay-key` to empty string
3. Binds `Ctrl+Super_L` to toggle Activities overview
4. Verifies settings were applied

### scripts/setup/uninstall.sh

1. Parses the backup at `~/.config/ubuntu-super-mod-backup.conf` strictly as `key=value` lines; its contents are never sourced or evaluated
2. Restores `overlay-key` and `toggle-overview` to the exact values recorded in the backup (values matching this mod's own settings, found in legacy backups, are never "restored")
3. Resets keys the backup cannot confirm to GNOME defaults, but only with explicit consent: a `y/N` prompt on a terminal, or `--defaults` when run non-interactively; without consent it aborts and changes nothing
4. Verifies the applied settings, then removes the backup. On any failure the backup is kept (recoverable) and the exit code is non-zero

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

uninstall.sh --> parse backup (strict key=value lines)
             --> gsettings set/reset (consent-gated) --> verify --> remove backup
```

## Dependencies

- `bash` - Script execution
- `gsettings` - GNOME settings CLI (part of glib2, pre-installed on all GNOME systems)
- GNOME Mutter (compositor) - Reads `overlay-key` setting
- GNOME Shell - Reads `toggle-overview` keybinding

No external packages or installations required.
