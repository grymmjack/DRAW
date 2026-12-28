#!/usr/bin/env bash
# farm-check.sh - build-check a branch on the DRAW build farm, and run the full QA
# suite on the Linux host, recording each host's state for the test dashboard
# (DEV/qa-dash.sh shows a panel per host: BUILDING / BUILT / FAILED, and titan's
# live QA run).
#
#   DEV/farm-check.sh build HOST [REF]       # sync HOST's DRAW-fstest worktree to REF, build
#   DEV/farm-check.sh build-all [REF]        # every farm host, in parallel
#   DEV/farm-check.sh qa [HOST] [REF] [REGEX] # build, then the QA suite (detached); HOST = titan
#                                            # (default, offscreen Xvfb), mac, thinkpad or daw (ONSCREEN -
#                                            # they take over that machine's screen for ~2h)
#                                            # refused unless REF is this checkout's HEAD, pushed, with all of
#                                            # main in it (QA_OTHER_REF=1 = another one on purpose)
#   DEV/farm-check.sh status                 # the recorded states
#   DEV/farm-check.sh stats [HOST...]        # copy the hosts' QA results into the local qa-stats ledger
#   QA_FARM_ENV='QA_TEST_TIMEOUT=1200' DEV/farm-check.sh qa ...   # extra env for the remote suite
#
# REF defaults to origin/<current branch>; a bare branch name (main) means origin's. Builds happen in each host's DRAW-fstest
# worktree (created if missing), never in the host's own checkout. Nothing opens a
# window: builds are compile-only; titan's suite runs under Xvfb, mac / thinkpad drive
# the real desktop (qa-harness drivers/macos, drivers/windows). Hosts = remote-dash.py.
# thinkpad's suite runs from C:\qa-runner (the desktop user can't read the SSH
# user's profile): its DRAW clone is synced to the same REF and gets the built exe.
# State: ~/.cache/qa-dash/farm/<host>.json
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
STATE=~/.cache/qa-dash/farm
mkdir -p "$STATE"
SSH=(ssh -o ConnectTimeout=8 -o BatchMode=yes)
QA_HOST=titan
REF_DEFAULT="origin/$(git rev-parse --abbrev-ref HEAD)"

# name|type|drawdir|compiler   (type: unix = make, win = qb64pe.exe over cmd, wsl = WSL driving the Windows exe)
HOSTS=(
  'mac|unix|$HOME/git/DRAW|$HOME/git/qb64pe/qb64pe'
  'titan|unix|$HOME/git/DRAW|$HOME/git/QB64pe/qb64pe'
  'daw|wsl|/mnt/c/Users/grymm/git/DRAW|/mnt/c/Users/grymm/git/QB64pe/qb64pe.exe'
  'thinkpad|win|C:\Users\grymmjack.thinkpad\git\DRAW|C:\Users\grymmjack.thinkpad\git\qb64pe\qb64pe.exe'
)

json_str() { local s=${1//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\r'/}; s=${s//$'\n'/ | }; printf '"%s"' "$s"; }

# record HOST key=value... (merged into the host's state file)
record() {
    local host=$1; shift
    python3 - "$STATE/$host.json" "$@" <<'PY'
import json, sys, time
f = sys.argv[1]
try:
    d = json.load(open(f))
except Exception:
    d = {}
for kv in sys.argv[2:]:
    k, _, v = kv.partition("=")
    d[k] = int(v) if v.lstrip("-").isdigit() else v
d["updated"] = int(time.time())
json.dump(d, open(f, "w"))
PY
}

# the OS a farm panel shows, and which [OS] lines of QA/known-failures.txt apply there
host_os() { case "$1" in mac) echo macOS ;; titan) echo Linux ;; daw) echo "Windows (WSL build)" ;; thinkpad) echo Windows ;; *) echo "" ;; esac; }

host_line() { local h; for h in "${HOSTS[@]}"; do [[ "${h%%|*}" == "$1" ]] && { echo "$h"; return 0; }; done; return 1; }

# far_ref REF - the REF to hand a host. A bare branch name ("main") would be the HOST's own
# local branch there, which nothing pulls: a night's suite ran on code 361 commits old
# (2026-12-25). So a branch origin has becomes origin/BRANCH; a SHA or a tag stays.
far_ref() {
    if [[ "$1" != origin/* ]] && git show-ref -q --verify "refs/remotes/origin/$1"; then echo "origin/$1"; else echo "$1"; fi
}

# remote script that syncs the worktree to REF and builds; prints "BUILD-OK <sha>" / "BUILD-FAIL"
build_cmd() {
    local type=$1 dir=$2 comp=$3 ref=$4
    case "$type" in
      unix) cat <<EOF
set -u
cd "$dir" || exit 1
[ -e "${dir}-fstest/.git" ] || git worktree add -q --detach "${dir}-fstest" >/dev/null 2>&1
cd "${dir}-fstest" || exit 1
git fetch -q --no-recurse-submodules origin && git checkout -q --detach "$ref" || { echo BUILD-FAIL checkout; exit 1; }
git submodule foreach --recursive -q 'git reset -q --hard; git clean -qfdx -e UX/native/build/' >/dev/null 2>&1
git submodule update -q --init --recursive --force || { echo BUILD-FAIL submodule; exit 1; }   # (else it compiles the old library)
GITHUB_HEAD_REF="${ref#origin/}" bash DEV/build-info.sh >/dev/null 2>&1   # "X.Y.Z (sha branch)", as make / CI build it
# the UX library (GUI SDK) first, where the checkout has it: DRAW links its archive
if [ -f includes/QB64_GJ_LIB/UX/native/build.sh ]; then bash includes/QB64_GJ_LIB/UX/native/build.sh > .farm-uxlib.log 2>&1 || { echo BUILD-FAIL uxlib; tail -5 .farm-uxlib.log; exit 1; }; fi
"$comp" -w -x -o DRAW.run DRAW.BAS > .farm-build.log 2>&1
if grep -q '^Output:' .farm-build.log; then echo "BUILD-OK \$(git rev-parse --short HEAD) \$(git -C includes/QB64_GJ_LIB rev-parse --short HEAD)"; else echo BUILD-FAIL; tail -5 .farm-build.log; fi
EOF
      ;;
      wsl) local g='"/mnt/c/Program Files/Git/cmd/git.exe"'; cat <<EOF
set -u
cd "$dir" || exit 1
[ -e "${dir}-fstest/.git" ] || $g worktree add -q --detach ../DRAW-fstest >/dev/null 2>&1
cd "${dir}-fstest" || exit 1
$g fetch -q --no-recurse-submodules origin && $g checkout -q --detach "$ref" || { echo BUILD-FAIL checkout; exit 1; }
$g submodule foreach --recursive -q "git reset -q --hard; git clean -qfdx -e UX/native/build/" >/dev/null 2>&1
$g submodule update -q --init --recursive --force || { echo BUILD-FAIL submodule; exit 1; }   # (else it compiles the old library)
"/mnt/c/Program Files/Git/bin/bash.exe" -c "GITHUB_HEAD_REF='${ref#origin/}' bash DEV/build-info.sh" >/dev/null 2>&1   # (Git Bash: WSL has no git, the version came out bare)
# the UX library (GUI SDK) with QB64-PE's own MinGW, through Git Bash (a Windows archive)
if [ -f includes/QB64_GJ_LIB/UX/native/build.sh ]; then
    "/mnt/c/Program Files/Git/bin/bash.exe" -c "cd '\$(wslpath -m "\$PWD")' && QB64PE='\$(wslpath -m "\$(dirname "$comp")")' bash includes/QB64_GJ_LIB/UX/native/build.sh" > .farm-uxlib.log 2>&1 || { echo BUILD-FAIL uxlib; tail -5 .farm-uxlib.log; exit 1; }
fi
"$comp" -w -x DRAW.BAS -o DRAW.exe > .farm-build.log 2>&1
if grep -q '^Output:' .farm-build.log; then echo "BUILD-OK \$($g rev-parse --short HEAD | tr -d '\r') \$($g -C includes/QB64_GJ_LIB rev-parse --short HEAD | tr -d '\r')"; else echo BUILD-FAIL; tail -5 .farm-build.log; fi
EOF
      ;;
      win) # one cmd.exe line (the UX library first, where the checkout has it, by Git Bash with QB64-PE's MinGW)
        local qbdir=${comp%\\*}; qbdir=${qbdir//\\//}
        printf '%s' "cd /d ${dir}-fstest && git fetch -q --no-recurse-submodules origin && git checkout -q --detach $ref && git submodule foreach --recursive -q \"git reset -q --hard && git clean -qfdx -e UX/native/build/\" >NUL 2>&1 & (git submodule update -q --init --recursive --force || (echo BUILD-FAIL submodule& exit 1)) & (set GITHUB_HEAD_REF=${ref#origin/}& \"C:\\Program Files\\Git\\bin\\bash.exe\" DEV/build-info.sh >NUL 2>&1 & ver >NUL) && (if exist includes\\QB64_GJ_LIB\\UX\\native\\build.sh \"C:\\Program Files\\Git\\bin\\bash.exe\" -c \"QB64PE=$qbdir bash includes/QB64_GJ_LIB/UX/native/build.sh\" > .farm-uxlib.log 2>&1) & ${comp} -w -x DRAW.BAS -o DRAW.exe > .farm-build.log 2>&1 & findstr /b /c:\"Output:\" .farm-build.log >NUL && (for /f %s in ('git rev-parse --short HEAD') do @echo BUILD-OK %s) || (echo BUILD-FAIL & powershell -NoProfile -Command \"Get-Content .farm-build.log -Tail 5\")"
      ;;
    esac
}

do_build() {
    local host=$1 ref=${2:-$REF_DEFAULT} line type dir comp out t0
    ref=$(far_ref "$ref")
    line=$(host_line "$host") || { echo "unknown host $host"; return 2; }
    IFS='|' read -r _ type dir comp <<< "$line"
    t0=$(date +%s)
    record "$host" kind=build state=building ref="$ref" started="$t0" finished=0 msg="" sha="" \
        os="$(host_os "$host")" known_failures="$PWD/QA/known-failures.txt"
    out=$("${SSH[@]}" "$host" "$(build_cmd "$type" "$dir" "$comp" "$ref")" 2>&1 | tr -d '\r' | grep -v 'already awake\|magic packet\|waiting for .* to boot')
    if grep -q '^BUILD-OK' <<< "$out"; then
        record "$host" state=built finished="$(date +%s)" sha="$(grep -m1 '^BUILD-OK' <<< "$out" | awk '{print $2}')" lib="$(grep -m1 '^BUILD-OK' <<< "$out" | awk '{print $3}')" msg="compiled"
        echo "$host: BUILT ($(( $(date +%s) - t0 ))s)"
    else
        record "$host" state=failed finished="$(date +%s)" msg="$(tail -3 <<< "$out" | tr '\n' ' ' | cut -c1-300)"
        echo "$host: FAILED"; tail -6 <<< "$out"
        return 1
    fi
}

# [Windows] a snippet for the runner's clone: the UX archive the build in FSTEST made, and the
# ux_link.bi naming it there - code-layer-standalone compiles a program that links it
ux_copy() { cat <<EOF
UXN=includes/QB64_GJ_LIB/UX/native
if [ -f "$1/\$UXN/ux_link.a" ]; then
    cp "$1/\$UXN/ux_link.a" "\$UXN/" && sed "s|\"[^\"]*-fstest/|\"\$(cygpath -m "\$PWD")/|" "$1/\$UXN/ux_link.bi" > "\$UXN/ux_link.bi"
fi
EOF
}

# a shell snippet that sets T to the tests matching REGEX
qa_tests() { printf '%s' "T=\$(ls tests | grep -E '$1' | sed 's|^|tests/|' | tr '\n' ' ')"; }

# right_branch REF REGEX - before a QA run: say what will be tested, and refuse what is not the
# work in this checkout (Rick, 2026-12-28: runs of the wrong branch, more than once). It must be the
# current branch's HEAD, pushed, with all of origin/main in it. Another one on purpose:
# QA_OTHER_REF=1 DEV/farm-check.sh qa ...
right_branch() {
    local ref=$1 here head sha miss bad=""
    git fetch -q origin || { echo "farm-check: git fetch failed - cannot tell what would be tested" >&2; return 1; }
    here=$(git rev-parse --abbrev-ref HEAD); head=$(git rev-parse HEAD)
    sha=$(git rev-parse -q --verify "$ref^{commit}") || { echo "farm-check: no such ref: $ref" >&2; return 1; }
    miss=$(git rev-list --count "$sha..origin/main")
    echo "farm-check: QA of $ref = $(git log -1 --format='%h %s' "$sha")"
    [[ "$sha" == "$head" ]] || bad+="  - this checkout is on $here at ${head:0:8}, not ${sha:0:8} (another branch, or not pushed)"$'\n'
    (( miss == 0 )) || bad+="  - $miss commits of origin/main are not in it"$'\n'
    [[ -z "$(git status --porcelain -uno -- '*.BI' '*.BM' '*.BAS' native QA/tests)" ]] || bad+="  - changes here are not committed: they would not be tested"$'\n'
    [[ -z "$bad" ]] && return 0
    printf '%s' "$bad" >&2
    [[ "${QA_OTHER_REF:-0}" == 1 ]] && { echo "  QA_OTHER_REF=1: going on" >&2; return 0; }
    echo "farm-check: NOT started. Push / switch, or QA_OTHER_REF=1 when it is meant." >&2; return 1
}

do_qa() {
    local host=$QA_HOST
    if host_line "${1:-}" >/dev/null; then host=$1; shift; fi
    local ref=${1:-$REF_DEFAULT} re=${2:-.} line type dir comp rdir probe=""
    ref=$(far_ref "$ref")
    # the REGEX is matched against FILE names (foo.sh): one that matches none left the
    # remote test list empty, and the harness ran the WHOLE suite (2026-12-09: '^(a|b)$'
    # started 706 tests on mac + thinkpad) - check it against the local tests first
    if [[ "$re" != "." ]] && ! command ls "$(dirname "$0")/../QA/tests" | grep -qE "$re"; then
        echo "farm-check: no test file matches '$re' (names end in .sh: '^(a|b)\\.sh\$')" >&2; return 2
    fi
    right_branch "$ref" || return 2
    do_stats "$host" >/dev/null 2>&1   # keep the run before (the start wipes its folder)
    # ... all but durations.tsv: the runner's per-test times, its ETA (without them every
    # test counts 20 s - the dashboard read 1:23 left on a 6 h remainder, 2026-12-16)
    do_build "$host" "$ref" || return 1
    line=$(host_line "$host"); IFS='|' read -r _ type dir comp <<< "$line"
    rdir="${dir}-fstest/QA/.farm-results"
    # (its output kept: the remote side says "started" - a sync that failed must not
    # read as a running suite, 2026-12-17. -f above: the QA clone is the runner's own,
    # a test file copied there by hand blocked the checkout)
    local log; log=$(mktemp)
    case "$host" in
      mac)
        rsync -a --exclude results/ --exclude .git/ "$HOME/git/qa-harness/" mac:git/qa-harness/ || return 1
        "${SSH[@]}" mac 'bash -s' <<REMOTE 2>&1 | grep -v 'already awake'
set -u; export PATH=/opt/homebrew/bin:\$PATH
cd ${dir}-fstest/QA && { mv .farm-results/durations.tsv .durations.keep 2>/dev/null; rm -rf .farm-results && mkdir -p .farm-results && { mv .durations.keep .farm-results/durations.tsv 2>/dev/null; true; }; } && $(qa_tests "$re") && \
~/git/qa-harness/drivers/macos/qa-run env ${QA_FARM_ENV:-} QA_HARNESS=\$HOME/git/qa-harness QA_RESULTS_DIR=$rdir ./draw-qa.sh --onscreen --rerun-passed \$T && echo started
REMOTE
        ;;
      thinkpad)
        rdir=/c/qa-runner/DRAW/QA/.farm-results; probe=gitbash
        tar czf - -C "$HOME/git/qa-harness" --exclude=results --exclude=.git . | "${SSH[@]}" thinkpad 'tar -xzf - -C C:/qa-runner/qa-harness' || return 1
        "${SSH[@]}" thinkpad '"C:\Program Files\Git\bin\bash.exe" -s' <<REMOTE 2>&1 | tr -d '\r' | grep -v 'already awake'
set -u
# qa-io.exe from its source when the harness brought a newer one (the copy above does not build it)
[ /c/qa-runner/qa-harness/drivers/windows/qa-io.cs -nt /c/qa-runner/bin/qa-io.exe ] && bash /c/qa-runner/qa-harness/drivers/windows/setup.sh >/dev/null 2>&1
cd /c/qa-runner/DRAW || exit 1
git fetch -q --no-recurse-submodules origin && git checkout -q -f --detach "$ref" && git submodule update -q --init --recursive --force || { echo "sync failed"; exit 1; }
cp "\$(cygpath -u '${dir}')-fstest/DRAW.exe" DRAW.exe || exit 1
$(ux_copy "\$(cygpath -u '${dir}')-fstest")
cd QA && { mv .farm-results/durations.tsv .durations.keep 2>/dev/null; rm -rf .farm-results && mkdir -p .farm-results && { mv .durations.keep .farm-results/durations.tsv 2>/dev/null; true; }; } && $(qa_tests "$re") && \
/c/qa-runner/qa-harness/drivers/windows/qa-run env ${QA_FARM_ENV:-} QA_HARNESS=/c/qa-runner/qa-harness QA_RESULTS_DIR=$rdir ./draw-qa.sh --onscreen --rerun-passed \$T && echo started
REMOTE
        ;;
      daw) # Windows QA through WSL: ssh lands in WSL, Git Bash runs the Windows driver
           # (qa-run -> the console user's Scheduled Task). The build is the WSL one
           # (${dir}-fstest/DRAW.exe); the dashboard reads the results over /mnt/c.
        rdir=/mnt/c/qa-runner/DRAW/QA/.farm-results; probe=
        tar czf - -C "$HOME/git/qa-harness" --exclude=results --exclude=.git . | "${SSH[@]}" daw 'mkdir -p /mnt/c/qa-runner/qa-harness && tar -xzf - -C /mnt/c/qa-runner/qa-harness' || return 1
        "${SSH[@]}" daw '"/mnt/c/Program Files/Git/bin/bash.exe" -s' <<REMOTE 2>&1 | tr -d '\r' | grep -v 'already awake'
set -u
[ /c/qa-runner/qa-harness/drivers/windows/qa-io.cs -nt /c/qa-runner/bin/qa-io.exe ] && bash /c/qa-runner/qa-harness/drivers/windows/setup.sh >/dev/null 2>&1
cd /c/qa-runner/DRAW || exit 1
git fetch -q --no-recurse-submodules origin && git checkout -q -f --detach "$ref" && git submodule update -q --init --recursive --force || { echo "sync failed"; exit 1; }
cp "${dir/#\/mnt\/c//c}-fstest/DRAW.exe" DRAW.exe || exit 1
$(ux_copy "${dir/#\/mnt\/c//c}-fstest")
cd QA && { mv .farm-results/durations.tsv .durations.keep 2>/dev/null; rm -rf .farm-results && mkdir -p .farm-results && { mv .durations.keep .farm-results/durations.tsv 2>/dev/null; true; }; } && $(qa_tests "$re") && \
/c/qa-runner/qa-harness/drivers/windows/qa-run env ${QA_FARM_ENV:-} QA_HARNESS=/c/qa-runner/qa-harness QA_RESULTS_DIR=/c/qa-runner/DRAW/QA/.farm-results ./draw-qa.sh --onscreen --rerun-passed \$T && echo started
REMOTE
        ;;
      *) # (only the nohup is backgrounded: "a && b & echo" backgrounds the whole &&-list,
         # which kept ssh's output open - farm-check sat there until the suite ended)
        rsync -a --exclude results/ --exclude .git/ "$HOME/git/qa-harness/" "$host:git/qa-harness/" || return 1
        "${SSH[@]}" "$host" "set -u; cd ${dir}-fstest/QA && { mv .farm-results/durations.tsv .durations.keep 2>/dev/null; rm -rf .farm-results && mkdir -p .farm-results && { mv .durations.keep .farm-results/durations.tsv 2>/dev/null; true; }; } && \
            $(qa_tests "$re") && \
            { nohup env ${QA_FARM_ENV:-} QB64PE=$comp QA_HARNESS=\$HOME/git/qa-harness QA_RESULTS_DIR=$rdir QA_XVFB_RES=3840x2160 setsid ./draw-qa.sh --rerun-passed \$T > .farm-results/runner.out 2>&1 < /dev/null & } && echo started" \
            2>&1 | grep -v 'already awake\|magic packet\|waiting for .* to boot'
        ;;
    esac > "$log" 2>&1   # (no pipe: the arms set rdir / probe)
    cat "$log"
    if ! grep -q '^started' "$log"; then
        rm -f "$log"; record "$host" state=failed finished="$(date +%s)" msg="the QA suite did not start"
        echo "$host: the QA suite did NOT start"; return 1
    fi
    rm -f "$log"
    record "$host" kind=qa state=qa-running results="$rdir" probe="$probe" qa_started="$(date +%s)" pattern="$re"
    echo "$host: QA suite started (results in $rdir) - watch it on ./DEV/qa-dash.sh"
}

# stats [HOST...] - copy each host's QA results (the run-*.tsv / .json, status.json) to
# ~/.cache/qa-harness/farm/<host>/ and add them to the local qa-stats ledger (SQLite,
# qa-harness bin/qa-stats) under that host + OS, so its failures are judged against the
# same OS's earlier runs. A farm run starts by wiping its results folder: do_qa runs
# this first, so the run before is kept here. Logs are not copied (they are big).
do_stats() {
    local hosts=("$@") host rdir probe dst f
    (( ${#hosts[@]} )) || for f in "$STATE"/*.json; do [[ -f "$f" ]] && hosts+=("$(basename "$f" .json)"); done
    for host in "${hosts[@]}"; do
        rdir=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1])).get('results',''))" "$STATE/$host.json" 2>/dev/null)
        probe=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1])).get('probe',''))" "$STATE/$host.json" 2>/dev/null)
        [[ -n "$rdir" ]] || continue
        dst="${XDG_CACHE_HOME:-$HOME/.cache}/qa-harness/farm/$host"; mkdir -p "$dst"
        local pull="cd $rdir 2>/dev/null && tar czf - \$(find . -maxdepth 1 -name 'run-*.tsv' -o -maxdepth 1 -name 'run-*.json' -o -maxdepth 1 -name status.json)"   # find: zsh (mac) refuses an unmatched glob
        if [[ "$probe" == gitbash ]]; then
            "${SSH[@]}" "$host" "\"C:\\Program Files\\Git\\bin\\bash.exe\" -lc \"$pull\"" 2>/dev/null | tar xzf - -C "$dst" 2>/dev/null
        else
            "${SSH[@]}" "$host" "$pull" 2>/dev/null | tar xzf - -C "$dst" 2>/dev/null
        fi
        # a run from a harness older than its run-<stamp>.json: status.json is that run's
        # (the farm keeps one run per folder) - give it the farm's record of ref + commit
        python3 - "$dst" "$STATE/$host.json" <<'PY'
import json, sys
from pathlib import Path
d, st = Path(sys.argv[1]), json.load(open(sys.argv[2]))
tsvs = sorted(d.glob("run-*.tsv"))
if tsvs and (d / "status.json").exists():
    own = tsvs[-1].with_suffix(".json")
    o = json.loads(own.read_text() or "{}") if own.exists() else {}
    if o and not o.get("derived"):
        m = o                              # the host's harness wrote the run's own record
    else:                                  # made here from status.json: remake it each time
        m = json.loads((d / "status.json").read_text() or "{}")
        m["derived"] = 1
    m.setdefault("sha", st.get("sha", "")); m["sha"] = m["sha"] or st.get("sha", "")
    m["branch"] = m.get("branch") or st.get("ref", "").replace("origin/", "")
    if not Path(m.get("known_failures") or "/nonexistent").exists():   # the path is the host's
        m["known_failures"] = st.get("known_failures", "")
    own.write_text(json.dumps(m))
PY
        QA_STATS_DB=${QA_STATS_DB:-} "$HOME/git/qa-harness/bin/qa-stats" ingest "$dst" --host "$host" --os "$(host_os "$host" | cut -d' ' -f1)"
    done
}

case "${1:-}" in
  stats)     shift; do_stats "$@" ;;
  build)     shift; do_build "$@" ;;
  build-all) shift; for h in "${HOSTS[@]}"; do do_build "${h%%|*}" "${1:-$REF_DEFAULT}" & done; wait ;;
  qa)        shift; do_qa "$@" ;;
  status)    for f in "$STATE"/*.json; do [[ -f "$f" ]] && { echo "== $(basename "$f" .json)"; cat "$f"; echo; }; done ;;
  *)         sed -n '2,14p' "$0"; exit 2 ;;
esac
