# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.0   | Yes       |
| 0.0.1   | No        |

## Security Model

Ubuntu Super Key Mod runs entirely in user space. It modifies GNOME settings via `gsettings`, which does not require elevated privileges. No files outside `~/.config/` are written.

### What This Tool Does

- Reads and writes GNOME dconf settings via `gsettings`
- Creates a backup file at `~/.config/ubuntu-super-mod-backup.conf`
- No network access
- No root/admin privileges required
- No data collection

### Attack Surface

This tool has minimal attack surface:

- **No network**: Purely local gsettings operations
- **No elevated privileges**: Runs as current user
- **No external dependencies**: Only bash and gsettings (pre-installed on GNOME)
- **Reversible**: Uninstall script restores original settings from backup

## Reporting a Vulnerability

If you discover a security issue, please report it responsibly:

1. **Email**: software@jasonpaulmichaels.co
2. **GitHub**: Open a [security advisory](https://github.com/sanchez314c/ubuntu-super-mod/security/advisories/new)

You should receive a response within 48 hours. Please do not open public issues for security vulnerabilities.
