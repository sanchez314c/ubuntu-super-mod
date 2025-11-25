# Contributing to Ubuntu Super Key Mod

Thank you for your interest in contributing!

## Development

### Prerequisites

- Ubuntu 22.04+ or GNOME-based Linux
- GNOME desktop environment
- Bash shell

### Testing Changes

```bash
# Test install
./scripts/setup/install.sh

# Verify settings
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview

# Test uninstall
./scripts/setup/uninstall.sh
```

## Code Style

- Use 4-space indentation in shell scripts
- Include comments for non-obvious operations
- Use `set -e` for error handling

## Pull Request Process

1. Fork the repository
2. Create a feature branch
3. Test your changes on GNOME
4. Submit a pull request

### Commit Messages

```
feat: Add custom keybinding support
fix: Handle missing backup file gracefully
docs: Update installation instructions
```

## Areas for Contribution

- Additional keybinding presets
- GUI configuration tool
- Support for other desktop environments
- Documentation improvements

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
