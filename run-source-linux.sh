#!/bin/bash
set -eo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Ubuntu Super Key Mod - Linux Source Runner ==="
echo ""

if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --uninstall, -u   Restore your original settings from the backup"
    echo "                    (GNOME defaults where the backup is missing/unusable)"
    echo "  --defaults        Confirm default reset without prompting (passed to uninstall)"
    echo "  --help, -h        Show this help message"
    echo ""
    echo "With no options, disables Super key overlay and binds Ctrl+Super to Activities."
    exit 0
fi

if ! command -v gsettings &>/dev/null; then
    echo "ERROR: gsettings not found. This tool requires GNOME desktop."
    exit 1
fi

if [ "$1" = "--uninstall" ] || [ "$1" = "-u" ]; then
    echo "Running uninstall..."
    shift
    ./scripts/setup/uninstall.sh "$@"
else
    echo "Running install..."
    ./scripts/setup/install.sh
fi
