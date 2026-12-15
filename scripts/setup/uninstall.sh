#!/bin/bash
#
# Ubuntu Super Key Mod - Uninstall Script
# Restores the original per-user settings recorded by install.
#
# Disposition of the backup:
#   Healthy backup   -> restore exactly the backed-up values (faithful)
#   Partial backup   -> restore the known key(s), reset unknown ones to the
#                       GNOME default, with explicit notice
#   Poisoned backup  -> values are this mod's own (written by pre-fix
#                       reinstalls); unusable, never "restored"
#   Missing/garbage  -> originals unknown
#   Anything not fully known requires explicit consent (--defaults flag or a
#   y/N prompt on a terminal) so prefs are never clobbered silently.
#
# Safety rules:
#   - Backup file contents are NEVER sourced or evaluated; they are parsed
#     strictly as key=value lines and passed to gsettings as single arguments.
#   - The backup is deleted only after a verified successful restore; any
#     failure keeps it recoverable.

set -eo pipefail

BACKUP_FILE="$HOME/.config/ubuntu-super-mod-backup.conf"
MOD_OVERLAY_CANON="''"
MOD_TOGGLE_CANON="['<Ctrl>Super_L']"
ASSUME_DEFAULTS=0

usage() {
    echo "Usage: uninstall.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --defaults   When the original values are unknown or unusable,"
    echo "               reset them to GNOME defaults without prompting"
    echo "  --help, -h   Show this help message"
}

for arg in "$@"; do
    case "$arg" in
        --defaults) ASSUME_DEFAULTS=1 ;;
        --help|-h)  usage; exit 0 ;;
        *)          echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
    esac
done

echo "=================================="
echo "  Ubuntu Super Key Mod - Uninstall"
echo "=================================="
echo ""

# Parse the backup strictly: key=value lines only (first occurrence wins,
# matching the first-backup-wins rule in install.sh). CR stripped for
# portability of files edited on Windows. Never sourced, never evaluated.
BK_OVERLAY=""
BK_TOGGLE=""
BK_HAS_OVERLAY=0
BK_HAS_TOGGLE=0

parse_backup() {
    local line
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            overlay-key=*)
                if [ "$BK_HAS_OVERLAY" -eq 0 ]; then
                    BK_OVERLAY="${line#overlay-key=}"
                    BK_HAS_OVERLAY=1
                fi
                ;;
            toggle-overview=*)
                if [ "$BK_HAS_TOGGLE" -eq 0 ]; then
                    BK_TOGGLE="${line#toggle-overview=}"
                    BK_HAS_TOGGLE=1
                fi
                ;;
        esac
    done < "$1"
}

HAVE_BACKUP=0
POISONED=0
USABLE_KEYS=0

if [ -f "$BACKUP_FILE" ]; then
    if [ -r "$BACKUP_FILE" ]; then
        HAVE_BACKUP=1
        parse_backup "$BACKUP_FILE"
        if [ "$BK_HAS_OVERLAY" -eq 1 ] && [ "$BK_HAS_TOGGLE" -eq 1 ] \
            && [ "$BK_OVERLAY" = "$MOD_OVERLAY_CANON" ] \
            && [ "$BK_TOGGLE" = "$MOD_TOGGLE_CANON" ]; then
            # Legacy artifact: a pre-fix reinstall captured the mod's own
            # values. "Restoring" them would silently re-apply the mod.
            POISONED=1
        fi
    else
        echo "WARNING: backup exists but is not readable: $BACKUP_FILE"
    fi
fi

if [ "$POISONED" -eq 1 ]; then
    BK_HAS_OVERLAY=0
    BK_HAS_TOGGLE=0
fi
USABLE_KEYS=$((BK_HAS_OVERLAY + BK_HAS_TOGGLE))

# [1/3] Classify what can be restored and gate on consent when it is not all of it
NEEDS_CONSENT=$((2 - USABLE_KEYS))
if [ "$POISONED" -eq 1 ]; then
    echo "[1/3] Backup is a legacy artifact: it contains this mod's own settings"
    echo "      instead of your originals (pre-fix reinstalls did this)."
    echo "      It cannot restore your true preferences and will not be used."
elif [ "$HAVE_BACKUP" -eq 1 ] && [ "$USABLE_KEYS" -eq 0 ]; then
    echo "[1/3] Backup exists but contains no usable settings:"
    echo "      $BACKUP_FILE"
elif [ "$USABLE_KEYS" -eq 1 ]; then
    echo "[1/3] Backup records only one of the two settings; the other will"
    echo "      be reset to its GNOME default."
elif [ "$HAVE_BACKUP" -eq 1 ]; then
    echo "[1/3] Backup found; restoring your original settings from:"
    echo "      $BACKUP_FILE"
else
    echo "[1/3] No backup found; your original settings are unknown."
fi

if [ "$NEEDS_CONSENT" -gt 0 ] && [ "$ASSUME_DEFAULTS" -ne 1 ]; then
    echo ""
    echo "Your original values cannot be fully restored from backup."
    echo "Unknown setting(s) would be reset to GNOME defaults."
    if [ -t 0 ]; then
        printf '%s' "Continue and reset unknown settings to defaults? (y/N) "
        read -r ANSWER
        case "$ANSWER" in
            y|Y|yes|YES) ;;
            *) echo "Aborted; nothing was changed."
               exit 1 ;;
        esac
    else
        echo ""
        echo "Refusing to continue non-interactively without explicit consent."
        echo "Re-run with --defaults to confirm resetting to GNOME defaults."
        exit 1
    fi
fi

# [2/3] Restore: faithful values where known, GNOME defaults where not
echo ""
echo "[2/3] Restoring settings..."
if [ "$BK_HAS_OVERLAY" -eq 1 ]; then
    echo "  overlay-key:     $BK_OVERLAY (from backup)"
    gsettings set org.gnome.mutter overlay-key "$BK_OVERLAY"
else
    echo "  overlay-key:     not recorded; resetting to GNOME default"
    gsettings reset org.gnome.mutter overlay-key
fi
if [ "$BK_HAS_TOGGLE" -eq 1 ]; then
    echo "  toggle-overview: $BK_TOGGLE (from backup)"
    gsettings set org.gnome.shell.keybindings toggle-overview "$BK_TOGGLE"
else
    echo "  toggle-overview: not recorded; resetting to GNOME default"
    gsettings reset org.gnome.shell.keybindings toggle-overview
fi

# [3/3] Verify: never claim success if the setters did not apply
echo "[3/3] Verifying settings..."
OVERLAY="$(gsettings get org.gnome.mutter overlay-key)"
TOGGLE="$(gsettings get org.gnome.shell.keybindings toggle-overview)"

VERIFY_FAILED=0
if [ "$BK_HAS_OVERLAY" -eq 1 ] && [ "$OVERLAY" != "$BK_OVERLAY" ]; then
    echo "VERIFICATION FAILED: overlay-key is $OVERLAY, expected $BK_OVERLAY"
    VERIFY_FAILED=1
fi
if [ "$BK_HAS_TOGGLE" -eq 1 ] && [ "$TOGGLE" != "$BK_TOGGLE" ]; then
    echo "VERIFICATION FAILED: toggle-overview is $TOGGLE, expected $BK_TOGGLE"
    VERIFY_FAILED=1
fi
if [ "$VERIFY_FAILED" -ne 0 ]; then
    echo ""
    echo "Uninstall FAILED. The backup has been kept (recoverable) at:"
    echo "  $BACKUP_FILE"
    exit 1
fi

echo ""
echo "=================================="
echo "  Uninstallation Complete!"
echo "=================================="
echo ""
echo "Current settings:"
echo "  overlay-key:     $OVERLAY"
echo "  toggle-overview: $TOGGLE"
echo ""
echo "Settings restored to your pre-install values (or GNOME defaults"
echo "where those were unknown)."
echo ""

# Clean up backup only after a verified successful restore
if [ -f "$BACKUP_FILE" ]; then
    rm -f "$BACKUP_FILE"
    echo "Backup file removed."
fi
echo ""
