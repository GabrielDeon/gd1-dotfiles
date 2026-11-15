#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ARCHIVE_PATH="${SCRIPT_DIR}/../../utils/CS2-settings-backup.tar.gz"
STEAM_DIR="${HOME}/.local/share/Steam"

if [[ ! -f "$ARCHIVE_PATH" ]]; then
  echo "CS2 configuration archive not found: $ARCHIVE_PATH" >&2
  exit 1
fi

mkdir -p -- "$STEAM_DIR"
tar -xzf "$ARCHIVE_PATH" -C "$STEAM_DIR"

echo "CS2 configurations applied to $STEAM_DIR"
