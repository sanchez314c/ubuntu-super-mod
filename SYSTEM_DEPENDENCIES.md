# System Dependencies

Dependencies that must be present on the host system. All are pre-installed on standard GNOME desktops.

| Dependency | Package | Required | Notes |
|-----------|---------|----------|-------|
| `bash` | bash (4+) | Yes | Script execution runtime |
| `gsettings` | libglib2.0-bin | Yes | GNOME settings CLI tool |
| GNOME Mutter | mutter | Yes | Compositor, reads `overlay-key` setting |
| GNOME Shell | gnome-shell (42+) | Yes | Desktop shell, reads `toggle-overview` keybinding |

## Verification

```bash
command -v bash && echo "bash: OK"
command -v gsettings && echo "gsettings: OK"
gsettings list-schemas | grep -q org.gnome.mutter && echo "mutter schema: OK"
gsettings list-schemas | grep -q org.gnome.shell.keybindings && echo "shell schema: OK"
```

## Install Missing (Ubuntu/Debian)

```bash
sudo apt install libglib2.0-bin gnome-shell mutter
```

On a standard Ubuntu Desktop installation, all dependencies are already present.
