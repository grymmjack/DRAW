#!/usr/bin/env bash
# DEV/qa/cov-refresh.sh - rebuild QA's coverage map in one go: the probed build
# (cov-build.sh), the whole suite on it recording which blocks each test runs, and
# the map (qa-map.py build). `draw-qa.sh --changed` selects tests from that map;
# qa-doctor.sh says when it is due (30+ commits behind HEAD, or 14+ days old).
#
#   DEV/qa/cov-refresh.sh [-j N]        N parallel workers (default 8; the CPU cap
#                                        lowers it on a loaded machine)
#
# Takes ~1h40 on 8 workers (2026-12-16, 16 cores). Offscreen (Xvfb): nothing shows.
# A test that fails still counts - the map is about which code a test runs, not
# whether it passed. Linux / macOS.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
COV="${XDG_CACHE_HOME:-$HOME/.cache}/qa-harness/cov/draw"
JOBS=8
[[ "${1:-}" == "-j" && -n "${2:-}" ]] && JOBS=$2
RUN="$COV/run-$(date +%Y%m%d-%H%M)"

"$ROOT/DEV/qa/cov-build.sh" "$COV" || exit 1
mkdir -p "$RUN/ids"
echo "cov-refresh: the suite on $JOBS workers -> $RUN (runner.out)"
( cd "$ROOT/QA" && QA_BROAD_OK=1 QA_COV_DIR="$RUN/ids" QA_RESULTS_DIR="$RUN/res" QA_STATS=0 \
    DRAW_BIN="$COV/src/DRAW-cov.run" ./draw-qa.sh --rerun-passed --jobs "$JOBS" > "$RUN/runner.out" 2>&1 )
n=$(find "$RUN/ids" -name '*.ids' | wc -l)
(( n > 0 )) || { echo "cov-refresh: no .ids files - see $RUN/runner.out" >&2; exit 1; }
python3 "$ROOT/DEV/qa/qa-map.py" build "$RUN/ids" || exit 1
python3 "$ROOT/DEV/qa/qa-map.py" status
# keep the newest run's ids only (40 MB each)
find "$COV" -maxdepth 1 -name 'run*' -type d ! -path "$RUN" -exec rm -rf {} + 2>/dev/null
exit 0
