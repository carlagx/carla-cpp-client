#!/usr/bin/env bash
set -Eeuo pipefail

CARLA_ROOT="${CARLA_ROOT:-$HOME/carla-build/carla}"
REPOSITORY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BINARY="$REPOSITORY_ROOT/vendor/CppClient/bin/cpp_client"

echo "CARLA C++ client repository status"
echo "=================================="
echo "Repository root: $REPOSITORY_ROOT"
echo "CARLA_ROOT: $CARLA_ROOT"
echo ""

if [ -d "$CARLA_ROOT/.git" ]; then
  echo "CARLA source repository: OK"
  echo "CARLA branch: $(git -C "$CARLA_ROOT" branch --show-current 2>/dev/null || true)"
else
  echo "CARLA source repository: MISSING"
fi

if [ -d "$CARLA_ROOT/Examples/CppClient" ]; then
  echo "CARLA Examples/CppClient: OK"
else
  echo "CARLA Examples/CppClient: MISSING"
fi

if [ -x "$BINARY" ]; then
  echo "Client binary: OK ($BINARY)"
else
  echo "Client binary: MISSING"
fi

echo ""
echo "Build command: ./scripts/build.sh"
echo "Run command:   ./scripts/run.sh 127.0.0.1 2000 10"
