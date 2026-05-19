#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIRECTORY="$REPOSITORY_ROOT/vendor/CppClient"

"$SCRIPT_DIR/bootstrap_from_carla.sh"

cd "$BUILD_DIRECTORY"
make

echo ""
echo "Build completed."
echo "Binary: $BUILD_DIRECTORY/bin/cpp_client"
