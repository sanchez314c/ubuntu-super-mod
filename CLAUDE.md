# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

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

# Uninstallation (restore defaults)
./scripts/setup/uninstall.sh
# or
./scripts/run-uninstall.sh
```

## Architecture

| Directory/File | Purpose |
|----------------|---------|
| `scripts/setup/install.sh` | Backs up settings, disables Super overlay, binds Ctrl+Super |
| `scripts/setup/uninstall.sh` | Restores default GNOME Super key behavior |
| `scripts/run-install.sh` | Convenience wrapper with GNOME detection |
| `scripts/run-uninstall.sh` | Convenience wrapper for uninstall |
| `docs/` | User documentation and tech stack |

### How It Works

**Install:**
1. Backs up current settings to `~/.config/ubuntu-super-mod-backup.conf`
2. Disables Super key overlay: `gsettings set org.gnome.mutter overlay-key ''`
3. Binds Ctrl+Super to Activities: `gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"`
4. Verifies settings applied

**Uninstall:**
1. Restores Super key overlay: `gsettings set org.gnome.mutter overlay-key 'Super_L'`
2. Resets toggle-overview to default: `gsettings reset org.gnome.shell.keybindings toggle-overview`
3. Removes backup file

### Key gsettings Paths

| Setting | Schema | Default |
|---------|--------|---------|
| `overlay-key` | `org.gnome.mutter` | `'Super_L'` |
| `toggle-overview` | `org.gnome.shell.keybindings` | `['Super_L']` |

## Configuration

Backup location: `~/.config/ubuntu-super-mod-backup.conf`

No persistent configuration - the scripts directly modify GNOME settings via gsettings.

## Requirements

- GNOME desktop environment
- Mutter window manager
- gsettings CLI tool (pre-installed on Ubuntu)

## Notes

- Changes take effect immediately (no restart required)
- If changes don't apply: `Alt+F2` → `r` → Enter (restart GNOME Shell)
- Works on any GNOME-based distribution using Mutter
- Linux only (GNOME-specific)
