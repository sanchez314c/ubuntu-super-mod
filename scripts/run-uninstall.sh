#!/bin/bash
#
# Ubuntu Super Key Mod - Quick Uninstall
# Convenience wrapper for uninstall script
#

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(uname -s)" != "Linux" ]; then
    echo "ERROR: This tool only works on Linux (GNOME)"
    exit 1
fi

exec "$SCRIPT_DIR/setup/uninstall.sh" "$@"
