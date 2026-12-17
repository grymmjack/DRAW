#!/usr/bin/env python3
"""qa-map - which QA tests a change can break: DRAW's test -> code map and the
test selection built on it.

    qa-map.py build IDS_DIR [--probes FILE]     the map, from a coverage run's
                                                <test>.ids files (DEV/qa/cov-build.sh,
                                                QA_COV_DIR) -> ~/.cache/qa-harness/cov/draw/map.json.gz
    qa-map.py select [BASE] [--why] [--max N]   the tests to run for the changes since
                                                BASE (default: HEAD = uncommitted
                                                work; a ref = BASE..HEAD + uncommitted)
    qa-map.py core                              the smallest set of tests that runs every
                                                block the suite runs (greedy cover)
    qa-map.py status                            the map's commit, age, size, hot blocks
    qa-map.py test NAME                         the files / routines a test runs
    qa-map.py who FILE[:LINE|:ROUTINE]          the tests that run that code

How a change maps to tests:
  * code (.BAS .BI .BM, DRAW's and QB64_GJ_LIB's): each changed line -> the innermost
    block around it in the CURRENT file (SUB / FUNCTION, CASE branch, IF branch -
    DEV/qa/qbcov.py's parser) -> the tests that ran that block when the map was
    made. Blocks are matched by key (routine + kind + header text + occurrence), not
    by line, so edits elsewhere do not shift them. A block the map does not know (new
    code) falls back to the block around it, then its routine. Module-level lines
    (CONST, DIM SHARED, TYPE fields, DECLARE) -> the blocks that use the names they
    declare.
  * a HOT block (run by more than HOT% of the tests: the main loop, render, config
    load) selects the CORE set instead of nearly everything.
  * QA/tests/X.sh -> X. A QA/*-lib.sh -> the tests that source it. QA/fixtures/F ->
    the tests that name F. native/NAME.h -> the blocks calling what its DECLARE
    LIBRARY declares. ASSETS/... -> tests naming the file or its folder.
  * changed code no test ran is listed as UNTESTED - a test to write.
"""
from __future__ import annotations

import gzip
import json
import os
import re
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import qbcov  # noqa: E402

CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "qa-harness" / "cov" / "draw"
MAP = Path(os.environ.get("QA_MAP") or CACHE / "map.json.gz")
HOT = float(os.environ.get("QA_MAP_HOT", "0.4"))   # share of the tests that makes a block hot
DEEP_MAX = int(os.environ.get("QA_MAP_DEEP", "30"))  # tests a changed hot routine adds for its inner blocks
TESTS = ROOT / "QA" / "tests"


# ── the map ───────────────────────────────────────────────────────────────────
def load_map() -> dict:
    if not MAP.is_file():
        sys.exit(f"qa-map: no map at {MAP} - build one: DEV/qa/cov-build.sh, a QA_COV_DIR run, qa-map.py build")
    with gzip.open(MAP, "rt") as f:
        m = json.load(f)
    # a test the map does not know yet that says "# QA-COV-AS: OTHER" (a split of OTHER, or a
    # test that drives the same code) takes OTHER's coverage until a map rebuild records its own
    have = {t: i for i, t in enumerate(m["tests"])}
    for f in sorted(TESTS.glob("*.sh")):
        if f.stem in have:
            continue
        try:
            head = f.read_text(errors="replace").split("\n", 40)[:40]
        except OSError:
            continue
        for line in head:
            mt = re.match(r"#\s*QA-COV-AS:\s*([\w.-]+)", line)
            if mt and mt.group(1) in have:
                m["tests"].append(f.stem)
                m["hits"].append(m["hits"][have[mt.group(1)]])
                break
    inv = defaultdict(list)
    for ti, ks in enumerate(m["hits"]):
        for k in ks:
            inv[k].append(ti)
    m["inv"] = inv
    m["kidx"] = {k: i for i, k in enumerate(m["keys"])}
    return m


def cmd_build(args: list) -> int:
    ids_dir = Path(args[0])
    probes_f = Path(args[args.index("--probes") + 1]) if "--probes" in args else CACHE / "src" / "qbcov-probes.json"
    probes = json.loads(probes_f.read_text())["probes"]
    key_of = {p["id"]: p["key"] for p in probes}
    keys = [p["key"] for p in probes]
    kidx = {k: i for i, k in enumerate(keys)}
    tests, hits = [], []
    for f in sorted(ids_dir.glob("*.ids")):
        ids = set()
        for ln in f.read_text().split():
            if ln.isdigit() and int(ln) in key_of:
                ids.add(kidx[key_of[int(ln)]])
        if not ids:
            continue
        tests.append(f.stem)
        hits.append(sorted(ids))
    commit = ""
    cf = probes_f.parent / "COMMIT"
    if cf.is_file():
        commit = " ".join(cf.read_text().split())
    m = {"commit": commit, "built": int(time.time()), "keys": keys, "tests": tests, "hits": hits,
         "blocks": {p["key"]: [p["file"], p["routine"], p["kind"]] for p in probes}}
    MAP.parent.mkdir(parents=True, exist_ok=True)
    with gzip.open(MAP, "wt") as f:
        json.dump(m, f, separators=(",", ":"))
    ran = len({k for h in hits for k in h})
    print(f"qa-map: {len(tests)} tests, {ran} of {len(keys)} blocks run by some test -> {MAP} ({MAP.stat().st_size // 1024} KB)")
    return 0


# ── the change ────────────────────────────────────────────────────────────────
def git(*a) -> str:
    return subprocess.run(["git", "-C", str(ROOT), *a], capture_output=True, text=True).stdout


def changed_lines(base: str) -> dict:
    """{path: set(new-side line numbers)} for BASE..worktree (lines a deletion sat
    between count as the line after it). Untracked files: every line."""
    out: dict = defaultdict(set)
    diff = git("diff", "-U0", "--no-color", base, "--", ".")
    cur = None
    for ln in diff.splitlines():
        if ln.startswith("+++ "):
            p = ln[4:]
            cur = None if p == "/dev/null" else p[2:] if p.startswith("b/") else p
            if cur:
                out.setdefault(cur, set())
        elif ln.startswith("@@") and cur:
            m = re.match(r"@@ -\d+(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", ln)
            if m:
                start = int(m.group(2))
                n = int(m.group(3)) if m.group(3) is not None else 1
                if n == 0:
                    out[cur].add(max(start, 1))      # a pure deletion after line `start`
                else:
                    out[cur].update(range(start, start + n))
        elif ln.startswith("--- ") and ln[4:] != "/dev/null":
            pass
    for p in git("ls-files", "--others", "--exclude-standard").splitlines():
        try:
            n = sum(1 for _ in open(ROOT / p, errors="replace"))
        except OSError:
            continue
        out[p] = set(range(1, n + 1))
    # a deleted file: its blocks are gone - whatever called them changed too
    return {k: v for k, v in out.items() if (ROOT / k).exists()}


def ident_decls(code: str) -> list:
    """names a module-level line declares or sets: CONST X, DIM SHARED X, X AS T
    (a TYPE field), X = (an assignment), DECLARE ... SUB / FUNCTION X."""
    names = []
    c = code.strip()
    m = re.match(r"(?i)CONST\s+(.*)", c)
    if m:
        names += [re.split(r"[\s=]", p.strip())[0] for p in m.group(1).split(",") if p.strip()]
    m = re.match(r"(?i)(?:RE)?DIM\s+(?:SHARED\s+)?(?:_PRESERVE\s+)?(.*)", c)
    if m:
        names += [re.split(r"[\s(]", p.strip())[0] for p in m.group(1).split(",") if p.strip()]
    m = re.match(r"(?i)(SUB|FUNCTION)\s+([A-Za-z_][\w.]*)", c)
    if m:
        names.append(m.group(2))
    m = re.match(r"^([A-Za-z_][\w.]*)\s+AS\s+", c, re.I)
    if m:
        names.append(m.group(1))
    return [re.sub(r"[%&!#$~`]+$", "", n) for n in names if n and re.match(r"[A-Za-z_]", n)]


_FILE_CACHE: dict = {}


def blocks_of(rel: str) -> tuple:
    if rel not in _FILE_CACHE:
        try:
            t = (ROOT / rel).read_bytes().decode("latin-1").replace("\r\n", "\n")
        except OSError:
            t = ""
        _FILE_CACHE[rel] = (t.split("\n"), qbcov.parse_blocks(t))
    return _FILE_CACHE[rel]


def code_files() -> list:
    return [p.relative_to(ROOT).as_posix() for p in qbcov.code_files(ROOT)]


def users_of(names: set, m: dict) -> set:
    """keys of the blocks (innermost) whose code names any of NAMES (whole word)."""
    if not names:
        return set()
    rx = re.compile(r"(?<![\w.])(" + "|".join(re.escape(n) for n in sorted(names)) + r")(?![\w])", re.I)
    out = set()
    for rel in code_files():
        lines, blocks = blocks_of(rel)
        hit_lines = [i for i, ln in enumerate(lines) if rx.search(qbcov.strip_comment(ln))]
        for i in hit_lines:
            b = innermost(blocks, i)
            if b is not None:
                out.add(qbcov.block_key(rel, b))
    return out


def innermost(blocks: list, i: int):
    best = None
    for b in blocks:
        if b["start"] <= i <= b["end"] and (best is None or b["end"] - b["start"] < best["end"] - best["start"]):
            best = b
    return best


def chain(blocks: list, i: int) -> list:
    """the blocks around line i, innermost first."""
    c = [b for b in blocks if b["start"] <= i <= b["end"]]
    return sorted(c, key=lambda b: b["end"] - b["start"])


def tests_naming(pattern: str) -> set:
    out = set()
    for f in TESTS.glob("*.sh"):
        try:
            if pattern in f.read_text(errors="replace"):
                out.add(f.stem)
        except OSError:
            pass
    return out


def select(base: str, m: dict) -> dict:
    """{"tests": {name: [reasons]}, "untested": [...], "hot": [...], "notes": [...]}"""
    ntests = len(m["tests"])
    hot_n = max(1, int(HOT * ntests))
    sel: dict = defaultdict(list)
    untested, hot, notes, hot_keys = [], [], [], []

    def add_key(key: str, why: str) -> bool:
        ki = m["kidx"].get(key)
        if ki is None:
            return False
        ts = m["inv"].get(ki, [])
        if not ts:
            untested.append(f"{key}  ({why})")
            return True
        if len(ts) > hot_n:
            hot.append(f"{key}  ({why}; run by {len(ts)} of {ntests} tests)")
            hot_keys.append(key)
            return True
        for t in ts:
            sel[m["tests"][t]].append(why)
        return True

    changes = changed_lines(base)
    for rel, lines in sorted(changes.items()):
        low = rel.lower()
        if rel.startswith("QA/tests/") and rel.endswith(".sh"):
            sel[Path(rel).stem].append("the test changed")
            continue
        if rel.startswith("QA/") and rel.endswith("-lib.sh"):
            for t in tests_naming(Path(rel).name):
                sel[t].append(f"sources {Path(rel).name}")
            continue
        if rel.startswith("QA/fixtures/"):
            for t in tests_naming(Path(rel).name):
                sel[t].append(f"uses fixture {Path(rel).name}")
            continue
        if low.endswith(qbcov.CODE_EXT) and not rel.startswith(tuple(f"{d}/" for d in qbcov.SKIP_DIRS)):
            flines, blocks = blocks_of(rel)
            module_names = set()
            for ln in sorted(lines):
                i = ln - 1
                if i >= len(flines):
                    continue
                code = qbcov.strip_comment(flines[i]).strip()
                if not code:
                    continue           # a comment / blank line changes nothing
                ch = chain(blocks, i)
                if not ch:
                    module_names.update(ident_decls(code))
                    continue
                done = False
                for b in ch:
                    key = qbcov.block_key(rel, b)
                    if add_key(key, f"{rel}:{ln} {b['routine']}"):
                        done = True
                        break
                if not done:
                    untested.append(f"{rel}:{ln} {ch[0]['routine']} {ch[0]['kind']} - new code, no test ran its routine")
            if module_names:
                # a name new in this change is used only by changed lines, mapped above:
                # its users are not "affected code" (NP_FRAME, added to NUMPAD.BI, took
                # in every test that pressed a key). A name that was there already (its
                # type / value changed) reaches every block that uses it.
                try:
                    was = subprocess.run(["git", "show", f"{base}:{rel}"], cwd=ROOT, capture_output=True, text=True).stdout
                except OSError:
                    was = ""
                fresh = {n for n in module_names if not re.search(r"(?i)(?<![\w$%&!#~])" + re.escape(n) + r"(?![\w])", was)}
                if fresh:
                    notes.append(f"{rel}: new names {', '.join(sorted(fresh))[:80]} - only their changed users are selected")
                module_names -= fresh
            if module_names:
                for key in sorted(users_of(module_names, m)):
                    add_key(key, f"{rel} declares {', '.join(sorted(module_names))[:60]}")
            continue
        if rel.startswith("native/") and low.endswith((".h", ".c", ".cpp")):
            stem = Path(rel).stem
            funcs = set()
            for cf in code_files():
                t = blocks_of(cf)[0]
                txt = "\n".join(t)
                for dm in re.finditer(r'(?is)DECLARE\s+(?:\w+\s+)?LIBRARY\s+"[^"]*' + re.escape(stem) + r'"(.*?)END\s+DECLARE', txt):
                    funcs.update(n for n in re.findall(r"(?im)^\s*(?:SUB|FUNCTION)\s+([A-Za-z_]\w*)", dm.group(1)))
            if funcs:
                for key in sorted(users_of(funcs, m)):
                    add_key(key, f"{rel} ({', '.join(sorted(funcs))[:50]})")
            else:
                notes.append(f"{rel}: no DECLARE LIBRARY names it")
            continue
        if rel.startswith("ASSETS/"):
            ts = tests_naming(Path(rel).name) | tests_naming(str(Path(rel).parent.relative_to("ASSETS")))
            for t in ts:
                sel[t].append(f"names {rel}")
            if not ts:
                notes.append(f"{rel}: no test names it (an asset change - the core set covers it if run)")
            continue
        if rel == "DRAW.cfg.default":
            notes.append("DRAW.cfg.default changed: QA builds its config from it - run the core set")
            hot.append("DRAW.cfg.default")
            continue
    # a hot routine changed: everyone runs it, but only some tests go into its inner
    # blocks (the branches that do the work) - those test it; at most DEEP_MAX a routine,
    # picked to run every such block (greedy)
    for rp in sorted({"::".join(k.split("::")[:2]) + "::" for k in hot_keys}):
        inner = [m["kidx"][k] for k in m["keys"] if k.startswith(rp) and "::ROUTINE::" not in k]
        inner = [ki for ki in inner if 0 < len(m["inv"].get(ki, [])) <= hot_n]
        remaining, picked = set(inner), []
        while remaining and len(picked) < DEEP_MAX:
            best = max({t for ki in remaining for t in m["inv"][ki]},
                       key=lambda t: len(remaining & set(m["hits"][t])), default=None)
            if best is None:
                break
            remaining -= set(m["hits"][best])
            picked.append(best)
        for t in picked:
            sel[m["tests"][t]].append(f"goes into {rp.split('::')[1]} (a hot routine that changed)")
    return {"tests": dict(sel), "untested": untested, "hot": hot, "notes": notes, "changes": changes}


def core_set(m: dict) -> list:
    """greedy set cover: few tests that together run every block the suite runs."""
    remaining = {k for h in m["hits"] for k in h}
    cover = [set(h) for h in m["hits"]]
    picked = []
    while remaining:
        best = max(range(len(cover)), key=lambda t: len(cover[t] & remaining))
        gain = cover[best] & remaining
        if not gain:
            break
        picked.append(m["tests"][best])
        remaining -= gain
    return picked


def hot_core(m: dict) -> list:
    """greedy cover of the HOT blocks only (run by more than HOT of the tests): the
    smoke set a change to code nearly every test runs gets - every hot block run
    once - instead of the whole-suite cover (core_set is ~2/3 of the suite)."""
    nt = len(m["tests"])
    hot = {int(k) for k, v in m["inv"].items() if len(v) > HOT * nt}
    remaining = set(hot)
    cover = [set(h) & hot for h in m["hits"]]
    picked = []
    while remaining:
        best = max(range(len(cover)), key=lambda t: len(cover[t] & remaining))
        gain = cover[best] & remaining
        if not gain:
            break
        picked.append(m["tests"][best])
        remaining -= gain
    return picked


def cmd_select(args: list) -> int:
    base = next((a for a in args if not a.startswith("-")), "HEAD")
    why = "--why" in args
    m = load_map()
    r = select(base, m)
    tests = dict(r["tests"])
    if r["hot"]:
        for t in hot_core(m):
            tests.setdefault(t, []).append("hot set (a block nearly every test runs changed)")
    existing = {f.stem for f in TESTS.glob("*.sh")}
    names = sorted(t for t in tests if t in existing)
    if "--json" in args:
        print(json.dumps({"tests": names, "why": {t: tests[t] for t in names}, "untested": r["untested"],
                          "hot": r["hot"], "notes": r["notes"]}, indent=1))
        return 0
    if why or "--plan" in args:
        print(f"# map: {m['commit'][:8]} built {time.strftime('%Y-%m-%d %H:%M', time.localtime(m['built']))}; base {base}; "
              f"{len(r['changes'])} files changed -> {len(names)} tests")
        for t in names:
            rs = sorted(set(tests[t]))
            print(f"{t:40s} {rs[0][:90]}" + (f"  (+{len(rs) - 1})" if len(rs) > 1 else ""))
        for h in r["hot"]:
            print(f"# HOT   {h[:140]}")
        for u in r["untested"]:
            print(f"# UNTESTED  {u[:140]}")
        for n in r["notes"]:
            print(f"# note  {n[:140]}")
    else:
        print("\n".join(names))
    return 0


def cmd_core(args: list) -> int:
    m = load_map()
    c = core_set(m)
    print("\n".join(c))
    print(f"# {len(c)} of {len(m['tests'])} tests run every block the suite runs", file=sys.stderr)
    return 0


def cmd_status(args: list) -> int:
    m = load_map()
    nt = len(m["tests"])
    ran = sum(1 for k in range(len(m["keys"])) if m["inv"].get(k))
    hotn = sum(1 for k, v in m["inv"].items() if len(v) > HOT * nt)
    head = git("rev-parse", "HEAD").strip()
    behind = git("rev-list", "--count", f"{m['commit'].split()[0]}..HEAD").strip() if m["commit"] else "?"
    print(f"map     {MAP}")
    print(f"commit  {m['commit'][:8]} ({behind} commits behind HEAD {head[:8]}), built {time.strftime('%Y-%m-%d %H:%M', time.localtime(m['built']))}")
    print(f"tests   {nt}   blocks {len(m['keys'])}, run by some test {ran} ({100 * ran // max(len(m['keys']), 1)}%), hot (> {int(HOT * 100)}% of tests) {hotn}")
    missing = sorted({f.stem for f in TESTS.glob('*.sh')} - set(m["tests"]))
    if missing:
        print(f"not in the map ({len(missing)}: new tests, or ran no code): {' '.join(missing[:12])}{' ...' if len(missing) > 12 else ''}")
    return 0


def cmd_test(args: list) -> int:
    m = load_map()
    if args[0] not in m["tests"]:
        sys.exit(f"qa-map: {args[0]} is not in the map")
    ks = m["hits"][m["tests"].index(args[0])]
    per = defaultdict(set)
    for k in ks:
        f, r, _ = m["blocks"][m["keys"][k]]
        per[f].add(r)
    for f in sorted(per, key=lambda f: -len(per[f])):
        print(f"{f:40s} {len(per[f]):4d} routines")
    return 0


def cmd_who(args: list) -> int:
    m = load_map()
    spec = args[0]
    f, _, rest = spec.partition(":")
    keys = set()
    if rest.isdigit():
        lines, blocks = blocks_of(f)
        for b in chain(blocks, int(rest) - 1):
            k = qbcov.block_key(f, b)
            if k in m["kidx"]:
                keys.add(k)
                break
    else:
        for k, (bf, r, _) in m["blocks"].items():
            if bf == f and (not rest or r == rest.upper()):
                keys.add(k)
    ts = set()
    for k in keys:
        ts.update(m["tests"][t] for t in m["inv"].get(m["kidx"][k], []))
    print("\n".join(sorted(ts)))
    print(f"# {len(ts)} tests, {len(keys)} blocks", file=sys.stderr)
    return 0


def main(argv: list) -> int:
    if not argv:
        print(__doc__)
        return 2
    cmd, args = argv[0], argv[1:]
    fn = {"build": cmd_build, "select": cmd_select, "core": cmd_core, "status": cmd_status,
          "test": cmd_test, "who": cmd_who}.get(cmd)
    if not fn:
        print(__doc__)
        return 2
    return fn(args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
