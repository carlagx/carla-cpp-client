#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BINARY="$REPOSITORY_ROOT/vendor/CppClient/bin/cpp_client"

HOST="${1:-127.0.0.1}"
PORT="${2:-2000}"
TIMEOUT_SECONDS="${3:-10}"

if [ ! -x "$BINARY" ]; then
  echo "Binary not found: $BINARY"
  echo "Run first: ./scripts/build.sh"
  exit 1
fi

exec "$BINARY" "$HOST" "$PORT" "$TIMEOUT_SECONDS"
