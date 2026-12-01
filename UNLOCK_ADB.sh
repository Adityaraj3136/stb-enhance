#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$SCRIPT_DIR/adb_unlock/unlock_adb.sh" "$@"
