# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Project Overview

**Ubuntu Super Key Mod** is a bash-based utility that prevents accidental activation of GNOME's Activities overview when palm-pressing the Super (Windows) key while typing. It rebinds the overview trigger from Super alone to `Ctrl+Super`.

**Stack**: Bash / gsettings / GNOME Mutter
**Platform**: Ubuntu 22.04+ / GNOME 42+

## Commands

```bash
# Installation
./scripts/setup/install.sh
# or
./scripts/run-install.sh

# Uninstallation (restores your original settings from the backup)
./scripts/setup/uninstall.sh
# or
./scripts/run-uninstall.sh
```

## Architecture

| Directory/File | Purpose |
|----------------|---------|
| `scripts/setup/install.sh` | Backs up settings, disables Super overlay, binds Ctrl+Super |
| `scripts/setup/uninstall.sh` | Restores the backed-up original settings (GNOME defaults only with consent) |
| `scripts/run-install.sh` | Convenience wrapper with GNOME detection |
| `scripts/run-uninstall.sh` | Convenience wrapper for uninstall |
| `tests/test-scripts.sh` | Test suite, including isolated GSettings integration tests |
| `docs/` | User documentation and tech stack |

### How It Works

**Install:**
1. Backs up current settings to `~/.config/ubuntu-super-mod-backup.conf` (first install only; reinstalls keep the existing first backup)
2. Disables Super key overlay: `gsettings set org.gnome.mutter overlay-key ''`
3. Binds Ctrl+Super to Activities: `gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"`
4. Verifies settings applied; exits non-zero if they did not

**Uninstall:**
1. Parses the backup strictly as `key=value` lines (never sourced or evaluated)
2. Restores the exact backed-up values; keys the backup cannot confirm reset to GNOME defaults only with explicit consent (`--defaults` or a `y/N` terminal prompt)
3. Verifies the applied settings, then removes the backup. On any failure the backup is kept and the script exits non-zero

### Key gsettings Paths

| Setting | Schema | Default |
|---------|--------|---------|
| `overlay-key` | `org.gnome.mutter` | `'Super_L'` |
| `toggle-overview` | `org.gnome.shell.keybindings` | `['Super_L']` |

### Testing

```bash
bash tests/test-scripts.sh
```

The integration tests build temp GLib schemas and a keyfile backend (`GSETTINGS_SCHEMA_DIR`, `GSETTINGS_BACKEND=keyfile`, temp `HOME`), so real desktop settings are never touched.

## Configuration

Backup location: `~/.config/ubuntu-super-mod-backup.conf`

No persistent configuration - the scripts directly modify GNOME settings via gsettings.

## Requirements

- GNOME desktop environment
- Mutter window manager
- gsettings CLI tool (pre-installed on Ubuntu)

## Notes

- Changes take effect immediately (no restart required)
- If changes don't apply: `Alt+F2` then `r` then Enter (restart GNOME Shell)
- Works on any GNOME-based distribution using Mutter
- Linux only (GNOME-specific)
