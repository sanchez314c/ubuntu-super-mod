# TODO

## Planned Features

- [ ] Custom keybinding option (let user choose their own alternative instead of Ctrl+Super)
- [ ] Support for additional GNOME keybinding modifications (e.g., window tiling shortcuts)
- [ ] Verification script that checks current state without modifying anything
- [ ] `.deb` package for system-level installation

## Known Limitations

- `run-source-mac.sh` and `run-source-windows.bat` are platform placeholders (this is a GNOME-only tool)
- Backup values are not restored from the backup file during uninstall; GNOME defaults are always used instead

## Completed

- [x] ShellCheck validation passes on all scripts (zero warnings)
- [x] `set -eo pipefail` on all shell scripts
- [x] gsettings command detection on entry point scripts
- [x] --help/-h flag on entry point scripts
- [x] --uninstall/-u flag on root entry point
- [x] Full documentation suite (15 docs)
- [x] GitHub templates (PR, issues) and CI workflow
- [x] Security audit remediation (removed `source` of backup file)
