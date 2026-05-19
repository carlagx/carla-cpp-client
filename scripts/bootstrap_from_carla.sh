#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CARLA_ROOT="${CARLA_ROOT:-$HOME/carla-build/carla}"
WORK_DIRECTORY="$REPOSITORY_ROOT/vendor/CppClient"
SOURCE_MAIN="$REPOSITORY_ROOT/src/main.cpp"

log() {
  echo "[bootstrap] $*"
}

fail() {
  echo "[bootstrap] ERROR: $*" >&2
  exit 1
}

log "Repository root: $REPOSITORY_ROOT"
log "CARLA root: $CARLA_ROOT"
log "Client build directory: $WORK_DIRECTORY"

[ -d "$CARLA_ROOT" ] || fail "CARLA_ROOT does not exist: $CARLA_ROOT"
[ -d "$CARLA_ROOT/Examples/CppClient" ] || fail "CARLA C++ example directory not found: $CARLA_ROOT/Examples/CppClient"
[ -f "$SOURCE_MAIN" ] || fail "Client source not found: $SOURCE_MAIN"

mkdir -p "$WORK_DIRECTORY"

# Copy the official C++ client build files from the CARLA repository.
# CARLA documents that external C++ clients should reuse this Makefile and adjust
# the first location variables to point to the correct CARLA source/build paths.
rsync -a --delete \
  --exclude build \
  --exclude bin \
  --exclude libcarla-install \
  "$CARLA_ROOT/Examples/CppClient/" \
  "$WORK_DIRECTORY/"

cp "$SOURCE_MAIN" "$WORK_DIRECTORY/main.cpp"

MAKEFILE="$WORK_DIRECTORY/Makefile"
[ -f "$MAKEFILE" ] || fail "Makefile was not copied from CARLA example."

python3 - "$MAKEFILE" "$CARLA_ROOT" <<'PY'
from pathlib import Path
import sys

makefile = Path(sys.argv[1])
carla_root = Path(sys.argv[2]).expanduser().resolve()
text = makefile.read_text(encoding="utf-8")
lines = text.splitlines()
replacements = {
    "CARLADIR": f"CARLADIR={carla_root}",
    "BUILDDIR": "BUILDDIR=$(CURDIR)/build",
    "BINDIR": "BINDIR=$(CURDIR)/bin",
    "INSTALLDIR": "INSTALLDIR=$(CURDIR)/libcarla-install",
    "TOOLCHAIN": "TOOLCHAIN=$(CURDIR)/ToolChain.cmake",
}
updated = []
seen = set()
for line in lines:
    stripped = line.strip()
    key = stripped.split("=", 1)[0] if "=" in stripped else ""
    if key in replacements:
        updated.append(replacements[key])
        seen.add(key)
    else:
        updated.append(line)

# If the Makefile format changed, prepend the required external-build variables.
missing = [key for key in replacements if key not in seen]
if missing:
    updated = [replacements[key] for key in replacements] + [""] + updated

makefile.write_text("\n".join(updated) + "\n", encoding="utf-8")
PY

log "Bootstrap completed."
log "Generated build directory: $WORK_DIRECTORY"
