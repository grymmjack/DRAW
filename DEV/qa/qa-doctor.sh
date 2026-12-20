#!/bin/bash
# qa-doctor.sh - is DRAW's QA in a state to trust? One screen of checks, each
# OK / WARN / BAD with the fix. Reads only (never kills, never builds).
#
#   ./DEV/qa/qa-doctor.sh
#
# Checks: the harness checkout (found, uncommitted / unpushed work), the QA binary
# against HEAD + the sources (a stale DRAW.run - or DRAW_BIN - tests old code), the coverage map
# (age, commits behind - --changed selects from it), leftover test processes (Xvfb,
# DRAW-qa / DRAW-cov), parallel lanes in use, the dashboard target, known-failures
# lines for tests that pass now (by the ledger) or no longer exist, tests calling OS tools,
# flaky tests (ledger, this OS) and the slowest tests.
set -u
DRAW_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
H="${QA_HARNESS:-$HOME/git/qa-harness}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/qa-harness"
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then G=$'\e[32m' Y=$'\e[33m' R=$'\e[31m' D=$'\e[2m' N=$'\e[0m'; else G="" Y="" R="" D="" N=""; fi
ok()   { printf '%s  OK  %s %s\n' "$G" "$N" "$1"; }
warn() { printf '%s WARN %s %s\n' "$Y" "$N" "$1"; [[ -n "${2:-}" ]] && printf '        %s%s%s\n' "$D" "$2" "$N"; }
bad()  { printf '%s BAD  %s %s\n' "$R" "$N" "$1"; [[ -n "${2:-}" ]] && printf '        %s%s%s\n' "$D" "$2" "$N"; }

echo "QA doctor - $(date '+%Y-%m-%d %H:%M') - $DRAW_ROOT"

# --- harness ---------------------------------------------------------------------
if [[ -x "$H/bin/qa" ]]; then
    dirty=$(git -C "$H" status --porcelain 2>/dev/null | wc -l)
    ahead=$(git -C "$H" rev-list --count '@{u}..HEAD' 2>/dev/null || echo "?")
    msg="harness $H ($(git -C "$H" log -1 --format='%h %cr' 2>/dev/null))"
    if (( dirty > 0 )); then warn "$msg: $dirty uncommitted files" "commit them, or the farm (which pulls) runs older harness code"
    elif [[ "$ahead" != 0 ]]; then warn "$msg: $ahead commits not pushed" "farm hosts pull the harness from origin: push before a farm run"
    else ok "$msg"; fi
else
    bad "harness not found at $H" "git clone git@github.com:grymmjack/qa-harness.git $H"
fi

# --- the QA binary ---------------------------------------------------------------
# the one the adapter launches: DRAW_BIN, else DRAW.run / DRAW.exe (make's own output -
# a `make BASENAME=DRAW-qa` build is NOT used unless DRAW_BIN names it)
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) defbin=DRAW.exe ;; *) defbin=DRAW.run ;; esac
bin="${DRAW_BIN:-$DRAW_ROOT/$defbin}"
if [[ -x "$bin" ]]; then
    newer=$(find "$DRAW_ROOT" \( -path "$DRAW_ROOT/.git" -o -path "$DRAW_ROOT/QA" -o -path "$DRAW_ROOT/DEV" -o -path "$DRAW_ROOT/SAMPLES" -o -path "$DRAW_ROOT/PLANS" \) -prune -o \
        \( -iname '*.bas' -o -iname '*.bi' -o -iname '*.bm' -o -name '*.h' \) -newer "$bin" -print 2>/dev/null | head -5)
    if [[ -n "$newer" ]]; then
        mk="make"; [[ "$(basename "$bin")" != "$defbin" ]] && mk="make BASENAME=$(basename "$bin" .run)"
        bad "$(basename "$bin") is older than the sources it tests" "rebuild: $mk   (newer: $(echo $newer | cut -c1-120))"
    else
        ok "$(basename "$bin") built $(date -r "$bin" '+%m-%d %H:%M'), no source newer"
    fi
else
    bad "no QA binary at $bin" "make"
fi

# --- coverage map ----------------------------------------------------------------
map="$CACHE/cov/draw/map.json.gz"
if [[ -f "$map" ]]; then
    st=$(python3 "$DRAW_ROOT/DEV/qa/qa-map.py" status 2>/dev/null | sed -n 2p)
    behind=$(grep -oE '\(([0-9]+) commits behind' <<< "$st" | grep -oE '[0-9]+' || echo 0)
    age=$(( ( $(date +%s) - $(date -r "$map" +%s) ) / 86400 ))
    if (( behind > 30 || age > 14 )); then
        warn "coverage map: $st" "refresh: DEV/qa/cov-refresh.sh (build + a full run + qa-map.py build, ~1h40 on 8 workers)"
    else ok "coverage map: $st"; fi
else
    warn "no coverage map ($map)" "--changed cannot select: DEV/qa/cov-refresh.sh builds it (~1h40 on 8 workers)"
fi

# --- leftovers -------------------------------------------------------------------
running=$(ps -eo args | grep -c "^bash .*bin/qa --adapter .*" )   # runner shells (a -j run: 1 + one per worker)
procs=$(ps -eo pid,etimes,args | awk '($3 ~ /(DRAW-qa|DRAW-cov)\.run$|Xvfb/ || ($3 ~ /DRAW\.(run|exe)$/ && $0 ~ /DRAW\.qa\.cfg/)) && $2 > 3600 {print $1" "int($2/3600)"h "$3" "$4}')
if [[ -n "$procs" ]]; then
    warn "test processes older than an hour ($running runner shell(s) live) - yours? (an Xvfb may be someone else's):" "$(echo "$procs" | head -5 | tr '\n' ';')"
else ok "no test process older than an hour ($running runner shell(s) live)"; fi

# --- lanes -----------------------------------------------------------------------
if [[ -d "$CACHE/par/lanes" ]]; then
    used=""; for f in "$CACHE"/par/lanes/*.lock; do
        [[ -e "$f" ]] || continue
        flock -n "$f" true 2>/dev/null || used+=" $(basename "$f" .lock)"
    done
    ok "parallel lanes in use:${used:- none}"
fi

# --- the dashboard target (.claude/qa-target.txt: --changed writes it, qa-dash --target) ---
tgt="$DRAW_ROOT/.claude/qa-target.txt"
if [[ -f "$tgt" ]]; then
    age=$(( ($(date +%s) - $(stat -c %Y "$tgt" 2>/dev/null || stat -f %m "$tgt")) / 3600 ))
    if (( age >= 24 )); then warn "dashboard target is ${age}h old ($(head -1 "$tgt" | cut -c1-60))" "clear it: ./DEV/qa-dash.sh --target-clear (or a new --changed run writes its own)"
    else ok "dashboard target: $(head -1 "$tgt" | cut -c1-60) (${age}h old)"; fi
else ok "no dashboard target set"; fi

# --- tests calling OS tools (the driver's job: they break on the other systems) ---
ost=$(grep -nE '\b(xdotool|xwininfo|xprop|wmctrl|cliclick)\b' "$DRAW_ROOT"/QA/tests/*.sh "$DRAW_ROOT"/QA/*-lib.sh 2>/dev/null \
      | grep -vE '^[^:]+:[0-9]+:\s*#' | grep -v 'qa-no-os-tools-in-tests.sh' | grep -vE '#.*\b(xdotool|xwininfo|xprop|wmctrl|cliclick)\b' \
      | cut -d: -f1 | sort -u | xargs -r -n1 basename | tr '\n' ' ')
if [[ -n "$ost" ]]; then bad "tests calling an OS input / window tool directly: $ost" "use the harness verbs (click, key, raw_seq ...) - they fail on macOS / Windows"
else ok "no test calls an OS input / window tool directly"; fi

# --- known-failures lines for tests that are gone -----------------------------------
if [[ -f "$DRAW_ROOT/QA/known-failures.txt" ]]; then
    gone=$(awk '!/^[[:space:]]*(#|$)/ {print $1}' "$DRAW_ROOT/QA/known-failures.txt" | sed 's/\.sh$//' | sort -u \
           | while read -r n; do [[ -f "$DRAW_ROOT/QA/tests/$n.sh" ]] || printf '%s ' "$n"; done)
    if [[ -n "$gone" ]]; then warn "known-failures lines for tests that no longer exist: $gone" "take them out of QA/known-failures.txt"
    else ok "known-failures.txt: every line names a test that exists"; fi
fi

# --- known failures that pass now (ledger, this OS: 3 passes in a row, 10 for a flaky line)
kf="$DRAW_ROOT/QA/known-failures.txt" db="$HOME/.local/share/qa-harness/qa-stats.db"
if [[ -f "$kf" && -f "$db" ]]; then
    os=$(uname -s); case "$os" in Darwin) os=macOS ;; MINGW*|MSYS*) os=Windows ;; esac
    stale=$(python3 - "$kf" "$db" "$os" <<'EOF'
import re, sqlite3, sys
kf, db, os_ = sys.argv[1:]
names = {}  # test -> passes in a row that clear it: 3, or 10 for a "flaky" line
for l in open(kf, errors="ignore"):
    l = l.strip()
    if not l or l.startswith("#"): continue
    tag = re.search(r"\[(linux|macos|windows)\]", l, re.I)
    if tag and tag.group(1).lower() != os_.lower(): continue
    n = l.split()[0].removesuffix(".sh")
    names[n] = max(names.get(n, 0), 10 if re.search(r"flak|intermittent|under load", l, re.I) else 3)
c = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
try:
    out = []
    for n in sorted(names):
        k = names[n]
        rows = c.execute("SELECT r.result FROM results r JOIN runs u ON u.id = r.run_id WHERE r.test = ? AND u.os LIKE ? AND r.result IN ('pass', 'fail') "
                         "ORDER BY u.started DESC LIMIT ?", (n, os_ + "%", k)).fetchall()
        if len(rows) == k and all(f == "pass" for (f,) in rows): out.append(n)
    print(" ".join(out))
except Exception as e:
    print(f"?{e}")
EOF
)
    if [[ "$stale" == \?* ]]; then warn "known-failures check skipped (ledger: ${stale#?})"
    elif [[ -n "$stale" ]]; then warn "known failures that pass now here (last 3 runs; a flaky line, last 10): $stale" "take their lines out of QA/known-failures.txt"
    else ok "known-failures.txt: no line for a test that passes now"; fi
fi

# --- flaky (ledger) ----------------------------------------------------------------
if [[ -x "$H/bin/qa-stats" ]]; then
    # (only tests that still exist - the ledger keeps one-off probes too)
    fos=$(uname -s); case "$fos" in Darwin) fos=macOS ;; MINGW*|MSYS*|CYGWIN*) fos=Windows ;; esac
    fl=$("$H/bin/qa-stats" flaky --os "$fos" --last 10 2>/dev/null | awk -v d="$DRAW_ROOT/QA/tests" 'NF == 3 && $1 ~ /%$/ { if ((getline _ < (d "/" $3 ".sh")) > 0) printf "%s(%s) ", $3, $1 }' | cut -c1-400)
    if [[ -n "$fl" ]]; then warn "flaky tests (ledger, $fos, each test's last 10 results):" "$fl"
    else ok "no flaky tests in the ledger"; fi
fi

# --- slowest tests (ledger) - where a speed cut pays most -----------------------------
if [[ -x "$H/bin/qa-stats" ]]; then
    osn=$(uname -s); case "$osn" in Darwin) osn=macOS ;; MINGW*|MSYS*|CYGWIN*) osn=Windows ;; esac
    sl=$("$H/bin/qa-stats" durations --os "$osn" 2>/dev/null | awk -F'\t' -v d="$DRAW_ROOT/QA/tests" \
        'NF == 2 && $2 > 0 { if ((getline _ < (d "/" $1 ".sh")) > 0) { t += $2; n++; print $2 "\t" $1 } } END { printf "TOTAL\t%d\t%d\n", t, n }' | sort -t$'\t' -k1,1nr)
    tot=$(grep '^TOTAL' <<< "$sl")
    top=$(grep -v '^TOTAL' <<< "$sl" | head -8 | awk -F'\t' '{ printf "%s %ds  ", $2, $1 }')
    if [[ -n "$top" ]]; then
        ok "slowest tests ($osn, ledger): $top"
        read -r _ ts tn <<< "${tot//$'\t'/ }"
        (( tn > 0 )) && ok "whole suite: $tn tests, $(( ts / 60 )) min one after another (-j 6 ~ $(( ts / 360 )) min) - run what a change touches: draw-qa.sh --changed"
    fi
fi
