#!/bin/bash
#
# Ubuntu Super Key Mod - Quick Install
# Convenience wrapper for install script
#

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(uname -s)" != "Linux" ]; then
    echo "ERROR: This tool only works on Linux (GNOME)"
    exit 1
fi

if [ -z "$XDG_CURRENT_DESKTOP" ] || [[ "$XDG_CURRENT_DESKTOP" != *"GNOME"* ]]; then
    echo "WARNING: GNOME desktop not detected"
    echo "Current desktop: $XDG_CURRENT_DESKTOP"
    echo ""
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

exec "$SCRIPT_DIR/setup/install.sh"
