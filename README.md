# Ubuntu Super Key Mod

Prevents accidental activation of GNOME Activities overview when palm-pressing the Super (Windows) key while typing. Rebinds the overview to `Ctrl+Super` instead.

## The Problem

The Super key alone triggers GNOME's Activities overview, which is annoying when you accidentally hit it with your palm while typing.

## The Solution

- Disables the Super key overlay trigger
- Rebinds Activities overview to `Ctrl+Super`

## Installation

```bash
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod
chmod +x scripts/setup/install.sh
./scripts/setup/install.sh
```

Or use the convenience entry point:

```bash
./run-source-linux.sh
```

## Uninstallation

Restores default GNOME behavior (Super key alone triggers Activities):

```bash
./scripts/setup/uninstall.sh
```

Or:

```bash
./run-source-linux.sh --uninstall
```

## Manual Commands

If you prefer to run the commands manually:

**Install (disable Super, bind Ctrl+Super):**
```bash
gsettings set org.gnome.mutter overlay-key ''
gsettings set org.gnome.shell.keybindings toggle-overview "['<Ctrl>Super_L']"
```

**Uninstall (restore defaults):**
```bash
gsettings set org.gnome.mutter overlay-key 'Super_L'
gsettings reset org.gnome.shell.keybindings toggle-overview
```

## Compatibility

- Ubuntu 22.04+
- GNOME 42+
- Any GNOME-based distribution using Mutter

## Notes

- Changes take effect immediately (no restart required in most cases)
- If the change doesn't apply immediately, restart GNOME Shell with `Alt+F2` → type `r` → Enter
- Or log out and back in

## License

MIT License - Do whatever you want with it.
