# Development

## Environment Setup

This project is pure bash. No build tools, package managers, or compilation needed.

### Requirements

- A GNOME desktop environment (Ubuntu 22.04+ or similar)
- `gsettings` CLI tool (pre-installed on GNOME)
- bash 4+

### Getting Started

```bash
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod
```

## Project Structure

```
ubuntu-super-mod/
├── scripts/
│   ├── setup/
│   │   ├── install.sh        # Core install logic
│   │   └── uninstall.sh      # Core uninstall logic
│   ├── run-install.sh        # Convenience wrapper
│   └── run-uninstall.sh      # Convenience wrapper
├── run-source-linux.sh       # Root-level entry point
├── run-source-mac.sh         # macOS placeholder (GNOME only)
├── run-source-windows.bat    # Windows placeholder (GNOME only)
├── resources/                # Icons and assets
├── tests/                    # Test directory
└── docs/                     # Documentation (TECHSTACK, FAQ, etc.)
```

## Making Changes

### Modifying the Keybinding

Edit `scripts/setup/install.sh` and change the `gsettings set` commands. The key settings are:

```bash
# Disable Super key overlay
gsettings set org.gnome.mutter overlay-key ''

# Bind Ctrl+Super to Activities
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

### Testing Changes

```bash
# Apply your changes
./scripts/setup/install.sh

# Verify settings
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview

# Revert
./scripts/setup/uninstall.sh
```

## Code Conventions

- Use `set -eo pipefail` at the top of all scripts
- Numbered step output (`[1/4] Doing something...`)
- Always verify settings after applying them
- Always backup before modifying
