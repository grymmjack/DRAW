#!/usr/bin/env python3
"""Fail when two CASEs of CMD_execute_action_run claim the same action id, or two
CMD_register lines name one (the command palette would run one thing for both names).

BASIC runs the first CASE that matches, so a second claim is dead code with no
warning from QB64-PE. Constants and `CASE a TO b` ranges are resolved, which a grep
for numbers misses (it has shipped with ids 1510, 1801, 2946 and 3200).

    python3 DEV/check-action-ids.py          # check (make runs it), exit 1 on a clash
    python3 DEV/check-action-ids.py --free N # the first free runs of N ids from 1000 up
"""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SRC = os.path.join(ROOT, "GUI", "COMMAND.BM")


def constants():
    """Every integer CONST of the tree's .BI files, by upper-case name."""
    raw = {}
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in (".git", "QA", "PLANS", "docs", "releases")]
        for f in files:
            if f.upper().endswith((".BI", ".BM")):
                for ln in open(os.path.join(base, f), encoding="latin-1"):
                    m = re.match(r"\s*CONST\s+(.*)", ln, re.I)
                    if m:
                        for part in m.group(1).split("'")[0].split(","):
                            if "=" in part:
                                k, v = part.split("=", 1)
                                raw.setdefault(k.strip().rstrip("%&").upper(), v.strip())
    return raw


def value(expr, raw, depth=0):
    """expr as a number, None when it is not a sum of numbers and constants."""
    total, sign = 0, 1
    for tok in re.findall(r"[+-]|[^\s+-]+", expr):
        if tok in "+-":
            sign = 1 if tok == "+" else -1
        elif tok.isdigit():
            total += sign * int(tok)
        elif depth < 8 and tok.rstrip("%&").upper() in raw:
            v = value(raw[tok.rstrip("%&").upper()], raw, depth + 1)
            if v is None:
                return None
            total += sign * v
        else:
            return None
    return total


def claims():
    raw = constants()
    lines = open(SRC, encoding="latin-1").read().split("\n")
    at = next(i for i, ln in enumerate(lines) if ln.startswith("SUB CMD_execute_action_run"))
    end = next(i for i in range(at, len(lines)) if lines[i].startswith("END SUB"))
    out, unread = [], []
    for i in range(at, end):
        m = re.match(r"        CASE (?!ELSE)([^':]+)", lines[i])  # the outer SELECT's CASEs: 8 spaces
        if not m:
            continue
        for part in m.group(1).split(","):
            ends = [value(p, raw) for p in re.split(r"\bTO\b", part)]
            if None in ends:
                unread.append((i + 1, part.strip()))
            else:
                out.append((ends[0], ends[-1], i + 1))
    return sorted(out), unread


def names():
    """(id, name, line) of every CMD_register."""
    raw, out = constants(), []
    for i, ln in enumerate(open(SRC, encoding="latin-1"), 1):
        m = re.match(r'\s*CMD_register\s+"([^"]*)",\s*"[^"]*",\s*\w+,\s*([^\':]+)', ln)
        if m:
            v = value(m.group(2).strip(), raw)
            if v is not None:
                out.append((v, m.group(1), i))
    return out


def main():
    got, unread = claims()
    if len(got) < 300:
        sys.exit(f"check-action-ids: only {len(got)} CASEs found - has CMD_execute_action_run changed shape?")
    if "--free" in sys.argv:
        n, at = int(sys.argv[-1]), 1000
        for a, b, _ in sorted(got + [(v, v, 0) for v, _, _ in names()]) + [(10000, 10000, 0)]:
            if a - at >= n:
                print(f"{at}-{a - 1}")
            at = max(at, b + 1)
        return
    bad = 0
    for ln, what in unread:
        print(f"GUI/COMMAND.BM:{ln}: cannot read CASE {what}")
        bad += 1
    for i, (a, b, ln) in enumerate(got):
        for c, d, ln2 in got[i + 1:]:
            if c > b:
                break
            print(f"GUI/COMMAND.BM:{max(ln, ln2)}: action {c}" + (f"-{min(b, d)}" if min(b, d) > c else "")
                  + f" is already handled at line {min(ln, ln2)} (that one runs, this one never)")
            bad += 1
    first = {}
    for v, name, ln in names():
        if v in first:
            print(f"GUI/COMMAND.BM:{ln}: {name}: action {v} is {first[v][0]} at line {first[v][1]} already")
            bad += 1
        first.setdefault(v, (name, ln))
    sys.exit(1 if bad else 0)


main()
