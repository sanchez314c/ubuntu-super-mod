# TODO

## Planned Features

- [ ] Custom keybinding option (let user choose their own alternative instead of Ctrl+Super)
- [ ] Support for additional GNOME keybinding modifications (e.g., window tiling shortcuts)
- [ ] Verification script that checks current state without modifying anything
- [ ] `.deb` package for system-level installation

## Known Limitations

- Ubuntu/GNOME only (by design; see the non-goals in `docs/PRD.md`)

## Completed

- [x] Faithful settings restore (first-backup-wins, verified restore, consent-gated defaults)
- [x] ShellCheck validation passes on all scripts (zero warnings)
- [x] `set -eo pipefail` on all shell scripts
- [x] gsettings command detection on entry point scripts
- [x] --help/-h flag on entry point scripts
- [x] --uninstall/-u flag on root entry point
- [x] Full documentation suite (15 docs)
- [x] GitHub templates (PR, issues) and CI workflow
- [x] Security audit remediation (removed `source` of backup file)
