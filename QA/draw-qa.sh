#!/bin/bash
# draw-qa.sh — DRAW's QA now runs through the standalone qa-harness toolkit:
#   github.com/grymmjack/qa-harness
#
# This is a thin wrapper. It picks the DRAW adapter and forwards every argument
# to the toolkit's runner, so the CLI is unchanged:
#
#   ./draw-qa.sh                    run all DRAW tests (offscreen by default)
#   ./draw-qa.sh tests/smoke.sh     run one/several test files
#   ./draw-qa.sh --changed [BASE]   run the tests the change touches (coverage map,
#                                   DEV/qa/qa-map.py; --changed-plan: list, run none)
#   ./draw-qa.sh -j 6 …             6 tests at once (offscreen, one Xvfb each)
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

# --changed [BASE]: run the tests whose code this change touches - the coverage map
# (DEV/qa/qa-map.py: diff vs BASE, default HEAD = uncommitted work, -> the tests
# that ran each changed block). The selection IS the seam, so the guard below lets
# it through. --changed-plan [BASE]: print the selection with reasons, run nothing.
qaArgs=(); qaChanged=0; qaPlan=0; qaBase=HEAD
while (( $# )); do
    case "$1" in
        --changed|--changed-plan)
            [[ "$1" == --changed-plan ]] && qaPlan=1
            qaChanged=1
            if [[ $# -gt 1 && "$2" != -* && "$2" != *.sh ]]; then qaBase=$2; shift; fi ;;
        *) qaArgs+=("$1") ;;
    esac
    shift
done
set -- ${qaArgs[@]+"${qaArgs[@]}"}   # (bash 3.2 - macOS - calls an empty array unbound)
if (( qaChanged )); then
    qaMap="$DRAW_ROOT/DEV/qa/qa-map.py"
    if (( qaPlan )); then python3 "$qaMap" select "$qaBase" --why; exit $?; fi
    qaSel=()   # (no mapfile: bash 3.2 on macOS)
    qaOut=$(python3 "$qaMap" select "$qaBase") || exit 2
    while IFS= read -r t; do [[ -n "$t" ]] && qaSel+=("$t"); done <<< "$qaOut"
    if (( ${#qaSel[@]} == 0 )); then
        echo "draw-qa: --changed $qaBase: no test runs the changed code (see --changed-plan for UNTESTED blocks)." >&2
        exit 0
    fi
    echo "draw-qa: --changed $qaBase -> ${#qaSel[@]} tests: ${qaSel[*]}" >&2
    for t in "${qaSel[@]}"; do set -- "$@" "$DRAW_ROOT/QA/tests/$t.sh"; done
    export QA_BROAD_OK=1
    # the dashboard's "needs to pass" panel shows this selection (QA_TARGET_KEEP=1: leave
    # the target file alone)
    if [[ "${QA_TARGET_KEEP:-}" != 1 && -d "$DRAW_ROOT/.claude" ]]; then
        { echo "CHANGED since $qaBase ($(git -C "$DRAW_ROOT" rev-parse --short HEAD 2>/dev/null), ${#qaSel[@]} tests)"
          printf '%s\n' "${qaSel[@]}"; } > "$DRAW_ROOT/.claude/qa-target.txt"
    fi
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
