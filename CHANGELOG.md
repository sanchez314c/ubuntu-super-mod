# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
