#!/usr/bin/env bash
# DEV/qa/cov-build.sh - build DRAW-cov.run: DRAW with a coverage probe in every block
# (DEV/qa/qbcov.py), for building QA's test -> code map (DEV/qa/qa-map.py).
#
#   DEV/qa/cov-build.sh [OUT_DIR]      default ~/.cache/qa-harness/cov/draw
#
# OUT_DIR/src is a copy of this checkout (synced, then probed), OUT_DIR/src/DRAW-cov.run
# the build, OUT_DIR/src/qbcov-probes.json the probe table and OUT_DIR/src/COMMIT the
# commit it was made from (+ "dirty" when the tree had changes). Run a test with
# QBCOV_FILE=<file> in its environment and DRAW appends the ids of the blocks it ran.
# Not make: make's generated-file checks (theme-props-gen --check) would see the probed
# copy as stale. Linux / macOS.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${1:-${XDG_CACHE_HOME:-$HOME/.cache}/qa-harness/cov/draw}"
SRC="$OUT/src"
QB64PE="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
mkdir -p "$SRC"
echo "cov-build: syncing $ROOT -> $SRC"
rsync -a --delete \
    --exclude=.git --exclude=/.claude --exclude=/PLANS --exclude=/docs \
    --exclude='/*.run' --exclude='/*.exe' --exclude='/*.pdf' --exclude='/*.log' \
    --exclude=/QA/results --exclude='/QA/.dock-dump*' \
    "$ROOT/" "$SRC/" || exit 1
python3 "$ROOT/DEV/qa/qbcov.py" instrument "$ROOT" "$SRC" || exit 1
( cd "$ROOT" && { git rev-parse HEAD; git diff --quiet HEAD -- . ':!SAMPLES' || echo dirty; } ) > "$SRC/COMMIT"
cd "$SRC" || exit 1
./DEV/build-info.sh >/dev/null 2>&1
includes/QB64_GJ_LIB/UX/native/build.sh >/dev/null || { echo "cov-build: the UX library did not build" >&2; exit 1; }
echo "cov-build: compiling (a few minutes)"
"$QB64PE" -w -x -f:MaxCompilerProcesses="${THREADS:-16}" -f:SplitObjectfiles=true -o DRAW-cov.run DRAW.BAS > "$OUT/build.log" 2>&1
if [[ ! -x DRAW-cov.run ]]; then
    echo "cov-build: FAILED - $OUT/build.log" >&2
    grep -iE "error|line [0-9]+" "$OUT/build.log" | head -20 >&2
    exit 1
fi
echo "cov-build: $SRC/DRAW-cov.run ($(head -1 COMMIT | cut -c1-8)$(sed -n 2p COMMIT | sed 's/^/ /'))"
