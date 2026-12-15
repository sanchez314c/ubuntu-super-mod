# Learnings

## gsettings vs dconf

`gsettings` is the recommended way to modify GNOME settings. `dconf` is the lower-level backend. Using `gsettings` ensures proper schema validation and change notification to running applications.

## Overlay Key is Mutter, Not Shell

The `overlay-key` setting belongs to `org.gnome.mutter`, not `org.gnome.shell`. This is because Mutter (the compositor) handles the raw key press before Shell sees it. If you only modify Shell keybindings, the Super key overlay still fires.

## Backup Strategy

The install script captures current gsettings values with `gsettings get` before modification, storing them to a backup file. This captures exact current values including custom user modifications, not just defaults. The first backup wins: reinstalls never overwrite it. The uninstall script parses the backup strictly as `key=value` lines (never sourced or eval'ed; sourcing user-writable files enables arbitrary code execution), restores the exact recorded values, verifies them, and removes the backup only after a verified success. Legacy backups that captured the mod's own values are detected and never restored; values the backup cannot confirm reset to GNOME defaults only with explicit consent (`--defaults` or a `y/N` terminal prompt).

## Changes Are Usually Immediate

gsettings writes to dconf, and GNOME Shell/Mutter listen for dconf change notifications. In most cases, the change takes effect within milliseconds. A Shell restart (`Alt+F2` then `r`) is only needed if the notification mechanism hiccups.

## GNOME Version Compatibility

The `overlay-key` schema was introduced in GNOME 3.x and hasn't changed through GNOME 46+. The `toggle-overview` keybinding format (string array) has also been stable. This means the tool works across a wide range of GNOME versions without modification.
