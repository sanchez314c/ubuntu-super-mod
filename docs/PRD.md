# Product Requirements Document (PRD)

**Project:** Ubuntu Super Key Mod
**Version:** 1.0.0
**Author:** Jason Paul Michaels
**Last Updated:** 2026-12-15

## Problem Statement

On GNOME desktop environments, the Super (Windows) key alone triggers the Activities overview. This is a frequent annoyance for users who accidentally palm-press the key while typing, especially on keyboards where the Super key sits close to the spacebar or thumb cluster. The accidental activation disrupts typing flow, pulls focus away from the active window, and requires an extra keypress or click to dismiss.

There is no built-in GNOME Settings UI toggle to disable this behavior. Users must know the exact `gsettings` commands to modify the relevant dconf keys.

## Solution

A bash CLI utility that:

1. Disables the Super key overlay trigger (prevents accidental Activities activation)
2. Rebinds the Activities overview to `Ctrl+Super` (preserves intentional access)
3. Backs up the user's original settings before modification
4. Provides a clean uninstall path that restores the user's original settings, falling back to GNOME defaults only with explicit consent when the backup is missing or unusable

## Target Users

- Ubuntu and GNOME desktop users who type frequently
- Users with keyboards where the Super key is easy to accidentally press (laptops, compact layouts)
- Power users who want the Super key free for custom shortcuts in other tools
- System administrators deploying GNOME workstations

## Functional Requirements

| ID | Requirement | Priority | Status |
|----|-------------|----------|--------|
| FR-1 | One-command install (disable Super overlay, bind Ctrl+Super) | Must | Done |
| FR-2 | One-command uninstall (restores original settings from backup; GNOME defaults only with consent) | Must | Done |
| FR-3 | Automatic backup of current settings before modification | Must | Done |
| FR-4 | Post-install verification output showing applied settings | Must | Done |
| FR-5 | Post-uninstall verification output showing restored settings | Must | Done |
| FR-6 | GNOME/gsettings detection with clear error on non-GNOME systems | Must | Done |
| FR-7 | Help flag (--help / -h) on entry point scripts | Should | Done |
| FR-8 | Uninstall flag (--uninstall / -u) on entry point script | Should | Done |

## Non-Functional Requirements

| ID | Requirement | Priority | Status |
|----|-------------|----------|--------|
| NF-1 | Zero external dependencies (only bash + gsettings, pre-installed on GNOME) | Must | Done |
| NF-2 | Instant effect (no restart required in most cases) | Must | Done |
| NF-3 | No root/sudo privileges required | Must | Done |
| NF-4 | Compatible with Ubuntu 22.04+ and GNOME 42+ | Must | Done |
| NF-5 | Safe to run multiple times (idempotent) | Must | Done |
| NF-6 | Works on both X11 and Wayland sessions | Must | Done |
| NF-7 | No network access, no data collection | Must | Done |
| NF-8 | All scripts pass ShellCheck with zero warnings | Should | Done |

## Non-Goals

- GUI configuration interface
- Custom keybinding picker (user chooses alternative binding)
- Support for non-GNOME desktops (KDE Plasma, XFCE, Cinnamon, etc.)
- Auto-apply on login / systemd service
- `.deb` or snap packaging
- Daemon or background process

## Architecture

```
User
 |
 v
run-source-linux.sh  (entry point, GNOME detection, --help/--uninstall flags)
 |
 +---> scripts/setup/install.sh   (backup -> disable overlay -> bind Ctrl+Super -> verify)
 |
 +---> scripts/setup/uninstall.sh (restore from backup -> consent-gated defaults -> verify -> remove backup)
```

**gsettings Keys Modified:**

| Schema | Key | Default | After Install |
|--------|-----|---------|---------------|
| `org.gnome.mutter` | `overlay-key` | `'Super_L'` | `''` |
| `org.gnome.shell.keybindings` | `toggle-overview` | `['Super_L']` | `['<Ctrl>Super_L']` |

**Backup Location:** `~/.config/ubuntu-super-mod-backup.conf`

## Success Criteria

1. Running `install.sh` disables Super key overlay and binds Ctrl+Super to Activities
2. Running `uninstall.sh` restores the user's original settings (or GNOME defaults only with explicit consent when they are unknown)
3. All scripts exit cleanly with appropriate error messages on non-GNOME systems
4. All scripts pass ShellCheck and bash syntax validation
5. Changes take effect without requiring logout or restart

## Version History

| Version | Date | Description |
|---------|------|-------------|
| 1.0.0 | 2026-03-14 | Production release with full documentation and repo standardization |
| 0.0.1 | 2025-01-16 | Initial release with basic install/uninstall scripts |
