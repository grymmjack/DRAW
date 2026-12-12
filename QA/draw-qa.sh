#!/bin/bash
# draw-qa.sh — DRAW's QA now runs through the standalone qa-harness toolkit:
#   github.com/grymmjack/qa-harness
#
# This is a thin wrapper. It picks the DRAW adapter and forwards every argument
# to the toolkit's runner, so the CLI is unchanged:
#
#   ./draw-qa.sh                    run all DRAW tests (offscreen by default)
#   ./draw-qa.sh tests/smoke.sh     run one/several test files
#   ./draw-qa.sh --onscreen …       drive the real screen (warns + ETA first)
#   ./draw-qa.sh --list | --status | --calibrate T | --pick | --report | --stop
#   ./draw-qa.sh --help             full toolkit help
#
# The harness implementation (ported from this script's own history — see git
# before 2026-08-12) lives in the toolkit: core/ + drivers/linux-x11/ +
# adapters/draw/. DRAW's tests in QA/tests/*.sh run unchanged.
#
# Requires the toolkit checked out. Default location ~/git/qa-harness; override
# with QA_HARNESS=/path/to/qa-harness.
set -u

QA_HARNESS="${QA_HARNESS:-$HOME/git/qa-harness}"
# Tell the DRAW adapter which DRAW checkout to use (this one), so the toolkit
# isn't pinned to a single path.
DRAW_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export DRAW_ROOT

if [[ ! -x "$QA_HARNESS/bin/qa" ]]; then
    echo "draw-qa: qa-harness toolkit not found at: $QA_HARNESS" >&2
    echo "  clone it:   git clone git@github.com:grymmjack/qa-harness.git \"$QA_HARNESS\"" >&2
    echo "  or set:     QA_HARNESS=/path/to/qa-harness ./draw-qa.sh ..." >&2
    exit 2
fi

# Test-scope guard - for Claude only (CLAUDECODE is set in Claude Code's shells; Rick's own
# runs are untouched). Rick's rule, broken six times (2026-10-08 .. 2026-12-11, memory
# feedback-test-scope): run ONLY the tests that touch the change. A run with no test files
# (= the whole suite) or more than 5 of them is refused unless QA_BROAD_OK=1 - which Claude
# sets only after asking Rick (the count + an ETA) and hearing yes.
if [[ -n "${CLAUDECODE:-}" && "${QA_BROAD_OK:-}" != 1 ]]; then
    qaRun=1; qaFiles=0
    for a in "$@"; do
        case "$a" in
            --list|--status|--calibrate|--pick|--report|--stop|--help|-h) qaRun=0 ;;
            *.sh) qaFiles=$((qaFiles + 1)) ;;
        esac
    done
    if (( qaRun && (qaFiles == 0 || qaFiles > 5) )); then
        echo "draw-qa: REFUSED - $( ((qaFiles)) && echo "$qaFiles test files" || echo "no test files = the WHOLE suite")." >&2
        echo "  Rick's rule: run only the tests that touch the change (the new test + its seams, <= 5)." >&2
        echo "  A broader run needs Rick's yes first: tell him the count and an ETA and ask." >&2
        echo "  Only after he agrees: QA_BROAD_OK=1 ./draw-qa.sh ..." >&2
        exit 3
    fi
fi

exec "$QA_HARNESS/bin/qa" --adapter "$QA_HARNESS/adapters/draw" "$@"
