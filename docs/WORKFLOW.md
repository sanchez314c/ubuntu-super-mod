# Development Workflow

## Branching

```
main ─── stable release
  └── feature/<name> ─── new features
  └── fix/<name> ─── bug fixes
```

## Making Changes

1. Branch from `main`
2. Edit the relevant script(s)
3. Test on a GNOME system (install then uninstall)
4. Verify settings with `gsettings get` commands
5. Commit with conventional format (`feat:`, `fix:`, `docs:`)
6. Open a PR

## Testing

Manual testing only (bash scripts modifying gsettings):

```bash
# Apply changes
./scripts/setup/install.sh

# Verify
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview

# Revert
./scripts/setup/uninstall.sh

# Verify revert
gsettings get org.gnome.mutter overlay-key
gsettings get org.gnome.shell.keybindings toggle-overview
```

## Release Process

1. Update version in `VERSION_MAP.md`
2. Update `CHANGELOG.md`
3. Tag: `git tag v1.x.x`
4. Push: `git push origin main --tags`
