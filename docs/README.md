# Documentation Index

Welcome to the Ubuntu Super Key Mod documentation.

## Quick Links

| Document | Description |
|----------|-------------|
| [Quick Start](QUICK_START.md) | 30-second install guide |
| [Installation](INSTALLATION.md) | Full setup instructions |
| [Troubleshooting](TROUBLESHOOTING.md) | Common issues and fixes |
| [FAQ](FAQ.md) | Frequently asked questions |
| [Architecture](ARCHITECTURE.md) | System design and data flow |
| [Development](DEVELOPMENT.md) | Dev environment setup |
| [API](API.md) | gsettings key reference |
| [Tech Stack](TECHSTACK.md) | Technologies used |

For the full documentation index, see [DOCUMENTATION_INDEX.md](DOCUMENTATION_INDEX.md).

## Quick Start

```bash
# Install (disable Super key, enable Ctrl+Super)
./scripts/setup/install.sh

# Uninstall (restores your original settings)
./scripts/setup/uninstall.sh
```

## How It Works

The mod changes two GNOME settings:

1. **Disables Super key overlay**: Prevents accidental Activities activation
2. **Rebinds to Ctrl+Super**: Maintains access to Activities overview

## Technology

See [TECHSTACK.md](TECHSTACK.md) for technical details.
