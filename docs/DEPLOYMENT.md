# Deployment

## Distribution

Ubuntu Super Key Mod is distributed as a git repository. Users clone and run directly.

### GitHub Release

1. Tag the release: `git tag v1.0.0`
2. Push the tag: `git push origin v1.0.0`
3. Create a GitHub release from the tag
4. Attach a zip of the repository (optional)

### Manual Installation on Target Systems

```bash
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod
./scripts/setup/install.sh
```

### One-liner Install (if hosted)

```bash
curl -sSL https://raw.githubusercontent.com/sanchez314c/ubuntu-super-mod/main/scripts/setup/install.sh | bash
```

Note: Users should inspect the script before piping to bash.

## Platform Support

| Platform | Status |
|----------|--------|
| Ubuntu 22.04+ | Supported |
| Ubuntu 24.04+ | Supported |
| Fedora (GNOME) | Should work (untested) |
| Arch (GNOME) | Should work (untested) |
| macOS | Not applicable (no GNOME) |
| Windows | Not applicable (no GNOME) |

## Post-Deployment Verification

After installation, verify:

```bash
gsettings get org.gnome.mutter overlay-key        # Should be ''
gsettings get org.gnome.shell.keybindings toggle-overview  # Should include '<Ctrl>Super_L'
```
