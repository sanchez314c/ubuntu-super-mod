# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed (2026-12-15 - Review pass)
- Removed the macOS/Windows placeholder runners: this is a GNOME-only tool,
  so launchers for other platforms could never work and implied support
  (tests and CI no longer reference them)
- Documentation aligned with the settings-restore behavior: CLAUDE.md,
  docs/PRD.md, docs/LEARNINGS.md, docs/TODO.md, docs/README.md,
  docs/BUILD_COMPILE.md, the PR template, and the README manual-uninstall note
- install.sh prints the real uninstall script path in its "To undo" hint
- Test suite cleanup: fixed stray-backslash grep warnings (removed the
  placeholder-runner checks, added a test for the undo-path hint; 68 tests)
- Removed personal workstation paths from the historical audit/pipeline logs
- CI workflow: explicit read-only `contents` permission for the workflow token
- Removed em dashes from README and docs prose (house writing style)
- Agent instructions: CLAUDE.md converted to AGENTS.md and removed; the
  AGENTS.md stub now carries the full project guidance (tests and docs index
  updated)
- Archive audit: rebuilt the 2026-02-07 snapshot without .git/ and the nested
  archive folder, dropped a duplicate 2026-03-14 archive that had archived the
  archive folder itself, converted the 2026-03-14 tar to zip, folded loose
  files away, and standardized archive/ to timestamp-named zips only
  (YYYYMMDD_HHMMSS.zip; no labels, tar, loose files, README or .gitignore)
- AUDIT_REPORT.md credits Jason Paul Michaels as auditor

### Fixed (2026-12-13 - Settings Restore Fidelity)
- CRITICAL: uninstall.sh no longer ignores the backup: it now restores the
  original per-user `overlay-key` and `toggle-overview` values recorded by
  install, instead of silently hardcoding GNOME defaults
- CRITICAL: install.sh no longer overwrites the backup on reinstall (the
  first backup is preserved byte-for-byte, so originals survive reinstalls)
- install/uninstall verify that setters actually applied and exit non-zero
  with a clear failure message when they did not
- Backup file is deleted only after a verified successful restore; any
  failure keeps it recoverable
- Safe disposition of legacy/partial/malformed/missing backups: poisoned
  legacy backups (containing the mod's own values from pre-fix reinstalls)
  are detected and never "restored"; unknown originals require explicit
  consent (`--defaults` flag or interactive y/N); prefs are never clobbered
  silently
- Backup writes are atomic (tmp + mv) with 0600 permissions

### Added (2026-12-13 - Settings Restore Fidelity)
- `--defaults` flag on uninstall.sh to explicitly reset unknown originals to
  GNOME defaults; forwarded by `run-uninstall.sh` and `run-source-linux.sh`
- GSettings integration tests using isolated temporary schemas and the
  keyfile backend (real desktop settings are never touched); suite is now
  74 tests covering faithful restore, first-backup-wins, failure paths,
  poisoned/CRLF/typed-GVariant backups, and a no-eval injection proof
- CI installs glib tools so the integration tests run on GitHub runners

### Planned
- Custom keybinding configuration
- GUI settings panel
- Multiple preset options

### Added (2026-04-05 - Pipeline Execution)
- Full test suite with 60 test cases (`tests/test-scripts.sh`)
- Test suite added to GitHub Actions CI workflow
- Expanded PRD with requirements tables and architecture diagram
- Updated documentation index with all 16 docs

### Changed (2026-04-05 - Pipeline Execution)
- CI workflow now runs test suite and shellchecks all 7 scripts
- Documentation index expanded and cross-linked
- Removed stale `.gitkeep` files from `tests/` and `docs/`

### Fixed (2026-03-14 - Forensic Audit Remediation)
- CRITICAL: Removed arbitrary code execution via `source` of backup file in uninstall.sh
- Fixed SECURITY.md version table (0.0.1 -> 1.0.0)
- Fixed broken link to non-existent `dev/tech-stack.md` in docs/README.md
- Added gsettings command detection to run-source-linux.sh and run-source-mac.sh
- Added `set -eo pipefail` to all 6 shell scripts for proper error handling
- Replaced duplicate AGENTS.md with reference to CLAUDE.md
- Fixed stale project structure tree in docs/DEVELOPMENT.md
- Added run-source scripts to CI ShellCheck targets
- Fixed README.md installation paths (pointed to old pre-restructure locations)
- Fixed CHANGELOG.md [Unreleased] section ordering
- Fixed docs/DEPLOYMENT.md version example (v0.0.2 -> v1.0.0)
- Fixed hardcoded user path in archive/ARCHIVE-README.md
- Added --help/-h flag to entry point scripts

## [1.0.0] - 2026-03-14

### Changed
- Version bumped to 1.0.0 (production-ready)
- Repository fully standardized with complete compliance audit

### Added
- Full documentation suite in `/docs/` (ARCHITECTURE, DEVELOPMENT, FAQ, WORKFLOW, etc.)
- DOCUMENTATION_INDEX.md linking all docs
- CODE_OF_CONDUCT.md
- SECURITY.md with security model docs
- CONTRIBUTING.md with dev guide
- GitHub templates (PR template, issue templates, CI workflow)
- Platform-specific run-source scripts (Linux, macOS, Windows)

### Fixed
- .gitignore expanded with full coverage (OS junk, build output, secrets, temp files)
- Archive backups renamed to proper timestamp format
- AGENTS.md synced with CLAUDE.md
- Removed stale `dev/tech-stack.md` (replaced by `docs/TECHSTACK.md`)

## [0.0.1] - 2025-01-16

### Added
- Initial release
- Install script to disable Super key overlay
- Rebind Activities overview to Ctrl+Super
- Uninstall script to restore defaults
- Automatic backup of current settings before modification
- Settings verification after install/uninstall

### Technical
- Uses `org.gnome.mutter overlay-key` to disable Super trigger
- Uses `org.gnome.shell.keybindings toggle-overview` for new binding
- Backup stored at `~/.config/ubuntu-super-mod-backup.conf`
