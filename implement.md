# Implementation Plan

## Current State (v1.0.0)

Ubuntu Super Key Mod is a bash utility that disables GNOME's Super key overlay and rebinds Activities to Ctrl+Super. Core functionality is complete and stable.

## Implemented (2026-12-13): Faithful settings restore

Discussion → decision → implementation:

- **Problem**: uninstall.sh ignored the backup and hardcoded GNOME defaults,
  and install.sh rewrote the backup on every run — so a reinstall permanently
  destroyed the user's true originals, and uninstall could not restore them.
- **Decision**:
  - First backup wins: install.sh never overwrites an existing backup.
  - Uninstall restores exactly the backed-up values (strict `key=value`
    parsing; contents never sourced/evaled), verifies the setters applied,
    and deletes the backup only after verified success.
  - Legacy poisoned backups (values equal to the mod's own targets, written
    by pre-fix reinstalls), partial backups, malformed/unreadable backups and
    missing backups all gate on explicit consent: `--defaults` flag or a
    y/N prompt on a terminal; non-interactive runs without consent refuse
    with a non-zero exit. Prefs are never clobbered silently.
  - Tests use an isolated GLib stack (`GSETTINGS_SCHEMA_DIR` temp schemas +
    `GSETTINGS_BACKEND=keyfile` + temp `HOME`/`XDG_CONFIG_HOME`), so real
    desktop settings are never touched; fault-injection gsettings shim covers
    failure paths. Red tests written before the fix (11 failing), then
    implemented to green (74/74).
- **Verification**: `bash tests/test-scripts.sh` → 74 passed, 0 failed;
  `git diff --check` clean; independent edge harness (12 checks: injection
  proof, partially-poisoned backup, wrappers, 0600 perms, consent gate)
  all passing. No commit — parent reviews and commits.

## Implemented (2026-12-15): Review pass

- Documentation aligned with the settings-restore behavior (CLAUDE.md,
  docs/PRD.md, docs/LEARNINGS.md, docs/TODO.md, docs/README.md,
  docs/BUILD_COMPILE.md, PR template, README manual-uninstall wording).
- Removed `run-source-mac.sh` and `run-source-windows.bat` (GNOME-only tool;
  placeholders implied unsupported platforms; copies in Pre-Trash).
- install.sh "To undo" hint now prints the real uninstall path; test added
  (watched failing first, then green).
- Test suite: stray-backslash grep warnings fixed; 68 passed, 0 failed.
- Personal workstation paths scrubbed from AUDIT_REPORT.md and PIPELINE_LOG.md.
- CLAUDE.md converted to AGENTS.md and removed (BASE-08); tests and docs
  index updated.
- Archive audit (BASE-10): 2026-02-07 zip rebuilt without .git/ and nested
  archive; duplicate 2026-03-14 archive (contained archive/) dropped to
  Pre-Trash; 2026-03-14 tar converted to zip (hash-verified); loose .md files
  folded away (identical to copies inside 20260207 zip); archive/ holds only
  timestamp-named zips (YYYYMMDD_HHMMSS.zip).
- AUDIT_REPORT.md auditor line credits Jason Paul Michaels.
- No screenshot kept: CLI-only tool, visual-app screenshot rule (UI-03) not
  applicable.

## Planned Features

### Custom Keybinding Option
Let users choose their own alternative keybinding instead of the hardcoded Ctrl+Super. Could use a config file or command-line argument.

### Verification Script
A read-only script that checks the current state of Super key settings without modifying anything. Useful for debugging.

### .deb Package
System-level installation via apt for easier distribution on Ubuntu/Debian systems.

## Technical Debt

- None currently (macOS/Windows placeholder scripts removed 2026-12-15)
