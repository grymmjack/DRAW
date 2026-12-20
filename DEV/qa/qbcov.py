#!/usr/bin/env python3
"""qbcov - block coverage for a QB64-PE program, and the block parser QA's test
selection shares with it.

    qbcov.py instrument SRC_ROOT OUT_ROOT [--main DRAW.BAS]
        copy SRC_ROOT's code files into OUT_ROOT (OUT_ROOT holds a copy of the tree
        already) with one probe per block, write OUT_ROOT/native/qbcov.h and
        OUT_ROOT/qbcov-probes.json (id -> file, routine, kind, key, start, end)
    qbcov.py blocks FILE            print the blocks of one file (debug)

A block is a SUB / FUNCTION body, a CASE branch, or a block IF's THEN / ELSEIF /
ELSE branch - the smallest units a test either runs or does not. Each probe is a
call `qbcov_hit <id>` inserted after the block's header line; the native side
(native/qbcov.h) keeps one byte per id and, the first time an id is hit, appends
it to $QBCOV_FILE with an unbuffered write(), so a DRAW the harness kills still
leaves its list.

Block KEYS survive edits elsewhere: file + routine + kind + the header's text +
its occurrence in the routine (CASE 2946, IF tool% = TOOL_BRUSH THEN #2), never a
line number. Start / end lines are those of the source the parse was made from.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import sys
from pathlib import Path

CODE_EXT = (".bas", ".bi", ".bm")
SKIP_DIRS = {".git", "DEV", "QA", "SAMPLES", "PLANS", ".claude", "docs", "TEST", "tests",
             "examples", "EXAMPLES", "test"}

RE_ROUTINE = re.compile(r"^(SUB|FUNCTION)\s+([A-Za-z_][A-Za-z0-9_.]*[%&!#$~`]*[%&!#$~`]*)", re.I)
RE_END_ROUTINE = re.compile(r"^END\s+(SUB|FUNCTION)\b", re.I)
RE_DECL_LIB = re.compile(r"^DECLARE\s+(DYNAMIC\s+|CUSTOMTYPE\s+|STATIC\s+)?LIBRARY\b", re.I)
RE_END_DECL = re.compile(r"^END\s+DECLARE\b", re.I)
RE_TYPE = re.compile(r"^TYPE\s+[A-Za-z_]", re.I)
RE_END_TYPE = re.compile(r"^END\s+TYPE\b", re.I)
RE_SELECT = re.compile(r"^SELECT\s+(EVERY)?CASE\b", re.I)
RE_CASE = re.compile(r"^CASE\b", re.I)
RE_END_SELECT = re.compile(r"^END\s+SELECT\b", re.I)
RE_IF_BLOCK = re.compile(r"^IF\b.*\bTHEN$", re.I)
RE_ELSEIF = re.compile(r"^ELSEIF\b.*\bTHEN$", re.I)
RE_ELSE = re.compile(r"^ELSE\b(\s*:.*)?$", re.I)
RE_END_IF = re.compile(r"^END\s*IF\b", re.I)


def strip_comment(s: str) -> str:
    """the code part of one physical line (no ' comment, no REM)."""
    out = []
    q = False
    for ch in s:
        if ch == '"':
            q = not q
        elif ch == "'" and not q:
            break
        out.append(ch)
    code = "".join(out).rstrip()
    if re.match(r"^\s*REM\b", code, re.I):
        return ""
    return code


def logical_lines(lines: list) -> list:
    """[(first_idx, last_idx, code)] - physical lines joined at a trailing ' _'."""
    out = []
    i = 0
    n = len(lines)
    while i < n:
        first = i
        code = strip_comment(lines[i])
        while (code.endswith(" _") or code == "_") and i + 1 < n:
            i += 1
            code = code[:-1].rstrip() + " " + strip_comment(lines[i]).strip()
        out.append((first, i, code.strip()))
        i += 1
    return out


def norm(code: str) -> str:
    return re.sub(r"\s+", " ", code.strip()).upper()


def parse_blocks(text: str) -> list:
    """blocks of one file: dicts kind / routine / header / start / end / insert_after
    (0-based physical line indexes; end = the block's last line)."""
    lines = text.split("\n")
    blocks = []
    routine = "(main)"
    routine_blk = None
    in_decl = in_type = False
    stack = []          # open IF / SELECT frames: {"kind", "branch": current block or None}
    seen = {}           # (routine, kind, header) -> count

    def new_block(kind, header, start, insert_after):
        k = (routine, kind, header)
        seen[k] = seen.get(k, 0) + 1
        b = {"kind": kind, "routine": routine, "header": header, "n": seen[k],
             "start": start, "end": None, "insert_after": insert_after}
        blocks.append(b)
        return b

    def close(b, end):
        if b is not None and b["end"] is None:
            b["end"] = end

    for first, last, code in logical_lines(lines):
        if not code or code.startswith("$"):
            continue
        # a line may hold several statements; blocks only open at the line start
        if in_decl:
            if RE_END_DECL.match(code):
                in_decl = False
            continue
        if in_type:
            if RE_END_TYPE.match(code):
                in_type = False
            continue
        if RE_DECL_LIB.match(code):
            in_decl = True
            continue
        if RE_TYPE.match(code):
            in_type = True
            continue
        m = RE_ROUTINE.match(code)
        if m:
            routine = m.group(2).upper()
            seen_reset = [k for k in seen if k[0] == routine]
            for k in seen_reset:
                del seen[k]
            stack.clear()
            routine_blk = new_block("ROUTINE", m.group(1).upper(), first, last)
            continue
        if RE_END_ROUTINE.match(code):
            for fr in stack:
                close(fr["branch"], first - 1)
            stack.clear()
            close(routine_blk, first)
            routine_blk = None
            routine = "(main)"
            continue
        if RE_SELECT.match(code):
            stack.append({"kind": "SELECT", "branch": None})
            continue
        if RE_CASE.match(code) and stack and stack[-1]["kind"] == "SELECT":
            close(stack[-1]["branch"], first - 1)
            stack[-1]["branch"] = new_block("CASE", norm(code.split(":")[0] if not code.upper().startswith("CASE ELSE") else "CASE ELSE"), first, last)
            continue
        if RE_END_SELECT.match(code) and stack and stack[-1]["kind"] == "SELECT":
            close(stack[-1]["branch"], first - 1)
            stack.pop()
            continue
        if RE_IF_BLOCK.match(code):
            stack.append({"kind": "IF", "branch": new_block("IF", norm(code), first, last)})
            continue
        if RE_ELSEIF.match(code) and stack and stack[-1]["kind"] == "IF":
            close(stack[-1]["branch"], first - 1)
            stack[-1]["branch"] = new_block("ELSEIF", norm(code), first, last)
            continue
        if RE_ELSE.match(code) and stack and stack[-1]["kind"] == "IF":
            close(stack[-1]["branch"], first - 1)
            stack[-1]["branch"] = new_block("ELSE", "ELSE", first, last)
            continue
        if RE_END_IF.match(code) and stack and stack[-1]["kind"] == "IF":
            close(stack[-1]["branch"], first - 1)
            stack.pop()
            continue
    n = len(lines) - 1
    for b in blocks:
        if b["end"] is None:
            b["end"] = n
    return blocks


def block_key(rel: str, b: dict) -> str:
    return f"{rel}::{b['routine']}::{b['kind']}::{b['header']}#{b['n']}"


def code_files(root: Path) -> list:
    out = []
    for d, dirs, files in os.walk(root):
        dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
        for f in files:
            if f.lower().endswith(CODE_EXT):
                out.append(Path(d) / f)
    return sorted(out)


NATIVE_H = r"""// qbcov.h - QA block coverage (DEV/qa/qbcov.py). One byte per probe id; the
// first hit of an id is appended to $QBCOV_FILE with write() (unbuffered: a DRAW
// the harness kills still leaves its list). No QBCOV_FILE = nothing written.
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#define QBCOV_MAX (1 << 20)
static unsigned char qbcov_seen[QBCOV_MAX];
static int qbcov_fd = -2;
void qbcov_hit(int32_t id) {
    if ((uint32_t)id >= QBCOV_MAX || qbcov_seen[id]) return;
    qbcov_seen[id] = 1;
    if (qbcov_fd == -2) {
        const char *p = getenv("QBCOV_FILE");
        qbcov_fd = (p && *p) ? open(p, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
    }
    if (qbcov_fd >= 0) {
        char b[16];
        int n = snprintf(b, sizeof b, "%d\n", (int)id);
        if (write(qbcov_fd, b, n) < 0) { qbcov_fd = -1; }
    }
}
"""

DECLARE = """DECLARE LIBRARY "./native/qbcov"
    SUB qbcov_hit (BYVAL id AS LONG)
END DECLARE
"""


def instrument(src: Path, out: Path, main: str) -> None:
    probes = []
    pid = 0
    for f in code_files(src):
        rel = f.relative_to(src).as_posix()
        raw = f.read_bytes()
        text = raw.decode("latin-1")
        crlf = "\r\n" in text
        t = text.replace("\r\n", "\n")
        blocks = parse_blocks(t)
        if not blocks:
            continue
        lines = t.split("\n")
        ins = {}
        for b in blocks:
            pid += 1
            probes.append({"id": pid, "key": block_key(rel, b), "file": rel, "routine": b["routine"],
                           "kind": b["kind"], "start": b["start"] + 1, "end": b["end"] + 1})
            ins.setdefault(b["insert_after"], []).append(pid)
        outl = []
        for i, ln in enumerate(lines):
            outl.append(ln)
            for p in ins.get(i, []):
                outl.append(f"qbcov_hit {p}")
        new = "\n".join(outl)
        if crlf:
            new = new.replace("\n", "\r\n")
        dst = out / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(new.encode("latin-1"))
    # the DECLARE goes first in the main file: .BI files run probes at include time
    mp = out / main
    mt = mp.read_bytes().decode("latin-1")
    nl = "\r\n" if "\r\n" in mt else "\n"
    ml = mt.split(nl)
    at = 0
    for i, ln in enumerate(ml):
        if re.match(r"^\s*'?\s*\$INCLUDE", ln, re.I) or re.match(r"^\s*'\$INCLUDE", ln, re.I):
            at = i
            break
    ml[at:at] = DECLARE.rstrip("\n").split("\n")
    mp.write_bytes(nl.join(ml).encode("latin-1"))
    (out / "native").mkdir(exist_ok=True)
    (out / "native" / "qbcov.h").write_text(NATIVE_H)
    (out / "qbcov-probes.json").write_text(json.dumps({"probes": probes}, separators=(",", ":")))
    print(f"qbcov: {pid} probes in {len({p['file'] for p in probes})} files -> {out}")


def main(argv: list) -> int:
    if len(argv) >= 3 and argv[0] == "instrument":
        main_file = "DRAW.BAS"
        if "--main" in argv:
            main_file = argv[argv.index("--main") + 1]
        instrument(Path(argv[1]).resolve(), Path(argv[2]).resolve(), main_file)
        return 0
    if len(argv) == 2 and argv[0] == "blocks":
        for b in parse_blocks(Path(argv[1]).read_text(errors="replace").replace("\r\n", "\n")):
            print(f"{b['start'] + 1:6d}-{b['end'] + 1:<6d} {b['kind']:7s} {b['routine']:30s} {b['header'][:60]}#{b['n']}")
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
