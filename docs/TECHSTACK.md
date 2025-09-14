# Technology Stack

| Technology | Version | Purpose |
|-----------|---------|---------|
| Bash | 4+ | Script execution |
| gsettings | (GNOME built-in) | Read/write GNOME dconf settings |
| GNOME Mutter | 42+ | Compositor that reads the `overlay-key` setting |
| GNOME Shell | 42+ | Desktop shell that reads `toggle-overview` keybinding |
| dconf | (system) | Backend database for gsettings |

## Why Bash?

The entire operation is two `gsettings` commands. No build tools, no dependencies, no runtime. Bash is the simplest possible approach for this task.

## System Requirements

- GNOME desktop environment (Ubuntu 22.04+ or equivalent)
- No additional packages needed. Everything is pre-installed on GNOME systems.
