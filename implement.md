# Implementation Plan

## Current State (v1.0.0)

Ubuntu Super Key Mod is a bash utility that disables GNOME's Super key overlay and rebinds Activities to Ctrl+Super. Core functionality is complete and stable.

## Planned Features

### Custom Keybinding Option
Let users choose their own alternative keybinding instead of the hardcoded Ctrl+Super. Could use a config file or command-line argument.

### Verification Script
A read-only script that checks the current state of Super key settings without modifying anything. Useful for debugging.

### .deb Package
System-level installation via apt for easier distribution on Ubuntu/Debian systems.

## Technical Debt

- Add automated tests (bats framework)
- Add ShellCheck validation to CI for all scripts
- Consider removing macOS/Windows placeholder scripts (GNOME-only tool)
