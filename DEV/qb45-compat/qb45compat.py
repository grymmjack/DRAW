#!/usr/bin/env python3
"""qb45compat.py - work around QB64-PE quirks that QuickBASIC 4.5 (and qbx64) reject.

QB64-PE accepts two things QB4.5 does not. Both are reported upstream:

  QB64pe#829  `SubName: stmt` at the start of a line. QB64-PE calls the SUB; QB4.5 / qbx64
              read `SubName:` as a LINE LABEL, so the call silently disappears.
              Fix: `CALL SubName: stmt`. This means the same thing in both compilers.
  QB64pe#830  Reserved words as TYPE member names (`name`, `width`, `key`, `val`, ...).
              Fix: rename the member and every `.member` use.

Usage (run from the project root; it walks every .bas/.bi/.bm/.inc below it, submodules too):
  qb45compat.py scan  [DIR]              # report both kinds; changes nothing
  qb45compat.py fix   [DIR] [--map old=new ...]
  qb45compat.py realign [DIR]            # after fix, in each git repo: restore TYPE column alignment

A keyword member with no entry in the map is reported, and `fix` refuses to run until you
give it a name with --map. Renames apply to code only, never to string literals. Comments
are left alone, so grep them for stale `x.oldname` afterwards. Field order and sizes don't
change, so binary files read or written with GET / PUT of these TYPEs are unaffected.

keywords.txt is qbx64's keyword table (src/compiler/keywords.hpp, qbx64 52483809):
the reserved-word list QB4.5 enforces, plus QB64's underscore keywords.
"""
import os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
KW = {l.strip().upper() for l in open(os.path.join(HERE, 'keywords.txt')) if l.strip()}
# DRAW's choices (2026-12-08); extend with --map.
MAP = {'name': 'label', 'width': 'wide', 'tab': 'tabNo', 'val': 'value', 'key': 'keyStr',
       'color': 'clr', 'pos': 'at', 'len': 'size', 'left': 'lft', 'right': 'rgt',
       'open': 'isOpen', 'err': 'errCode', 'smooth': 'smoothing'}
SUF = r'[$%&!#~`]*'
SRC = re.compile(r'\.(bas|bi|bm|inc)$', re.I)


def is_kw(n):
    b = re.sub(SUF + '$', '', n).upper()
    return b in KW or b + '$' in KW


def files(root):
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d != '.git']
        for f in fn:
            if SRC.search(f):
                yield os.path.join(dp, f)


def read(p):
    return open(p, encoding='latin-1', newline='').read().split('\n')


def write(p, L):
    open(p, 'w', encoding='latin-1', newline='').write('\n'.join(L))


def code_and_comment(line):
    """split at the first ' outside a string literal"""
    q = False
    for i, c in enumerate(line):
        if c == '"':
            q = not q
        elif c == "'" and not q:
            return line[:i], line[i:]
    return line, ''


def newname(old):
    n = MAP[re.sub(SUF + '$', '', old).lower()]
    return n.upper() if old.isupper() and len(old) > 1 else n


# ---- SubName: --------------------------------------------------------------------------
def sub_colon(root, fix):
    subs = set()
    for p in files(root):
        for l in read(p):
            m = re.match(r'\s*SUB\s+([A-Za-z_][\w.]*)', l, re.I)
            if m:
                subs.add(m.group(1).upper())
    n = 0
    for p in files(root):
        L = read(p)
        ch = False
        for i, l in enumerate(L):
            m = re.match(r'(\s*)([A-Za-z_][\w.]*):(?!=)(.*)$', l)
            if m and m.group(2).upper() in subs:
                n += 1
                print(f"  {os.path.relpath(p, root)}:{i + 1}: {l.strip()[:90]}")
                if fix:
                    L[i] = m.group(1) + 'CALL ' + m.group(2) + ':' + m.group(3)
                    ch = True
        if ch:
            write(p, L)
    print(f"SubName: lines: {n}" + (" (CALL added)" if fix else ""))


# ---- keyword TYPE members --------------------------------------------------------------
def members(root, fix):
    decls, unmapped = [], set()
    pat = re.compile(r'(?<=[\w)\]])\.(' + '|'.join(map(re.escape, MAP)) + r')(' + SUF + r')(?![\w])', re.I)
    uses = 0
    for p in files(root):
        L = read(p)
        ch = False
        intype = None
        for i, l in enumerate(L):
            if re.match(r'\s*REM\b', l, re.I):
                continue
            code, cmt = code_and_comment(l)
            s = code.strip()
            if not intype and re.match(r'TYPE\s+\w+\s*$', s, re.I):
                intype = s.split()[1]
                continue
            if intype and re.match(r'END\s+TYPE\b', s, re.I):
                intype = None
                continue
            if intype:
                m = re.match(r'(\s*)(\w+)(' + SUF + r')(\s+AS\b.*)$', code, re.I)
                if m and is_kw(m.group(2)):
                    decls.append((os.path.relpath(p, root), i + 1, intype, m.group(2)))
                    if m.group(2).lower() not in MAP:
                        unmapped.add(m.group(2).lower())
                    elif fix:
                        L[i] = m.group(1) + newname(m.group(2)) + m.group(3) + m.group(4) + cmt
                        ch = True
                m2 = re.match(r'\s*AS\s+[\w ]+?\s+(\w.*)$', code, re.I)
                if m2 and any(is_kw(x.strip()) for x in m2.group(1).split(',')):
                    print(f"  HAND-EDIT (AS type a, b form): {p}:{i + 1}: {l.strip()}")
                continue
            parts = code.split('"')   # even indexes are outside string literals
            c0 = 0
            for k in range(0, len(parts), 2):
                parts[k], c = pat.subn(lambda m: '.' + newname(m.group(1)) + m.group(2), parts[k])
                c0 += c
            if c0:
                uses += c0
                if fix:
                    L[i] = '"'.join(parts) + cmt
                    ch = True
        if ch:
            write(p, L)
    for d in decls:
        print("  %s:%d  TYPE %s  .%s" % d)
    print(f"keyword members: {len(decls)} declarations, {uses} uses (of mapped names)")
    return unmapped


def realign(repo):
    """for each changed `name AS` line, put AS back in the column it had at HEAD"""
    out = subprocess.run(['git', '-C', repo, 'diff', '--name-only'], capture_output=True, text=True).stdout
    n = 0
    for f in out.split():
        p = os.path.join(repo, f)
        if not (os.path.isfile(p) and SRC.search(f)):
            continue
        old = subprocess.run(['git', '-C', repo, 'show', 'HEAD:' + f], capture_output=True).stdout.decode('latin-1').split('\n')
        new = read(p)
        if len(old) != len(new):
            continue
        ch = False
        for i, (o, w) in enumerate(zip(old, new)):
            rx = r'(\s*\w+' + SUF + r')(\s+)(AS\b.*)$'
            mo, mn = re.match(rx, o, re.I), re.match(rx, w, re.I)
            if o != w and mo and mn and mo.group(3) == mn.group(3):
                col = len(mo.group(1)) + len(mo.group(2))
                new[i] = mn.group(1) + ' ' * max(1, col - len(mn.group(1))) + mn.group(3)
                ch = True
                n += 1
        if ch:
            write(p, new)
    print(f"{repo}: {n} declaration lines realigned")


def main():
    a = sys.argv[1:]
    if not a or a[0] not in ('scan', 'fix', 'realign'):
        print(__doc__)
        sys.exit(2)
    cmd = a.pop(0)
    while '--map' in a:
        i = a.index('--map')
        o, n = a[i + 1].split('=')
        MAP[o.lower()] = n
        del a[i:i + 2]
    root = a[0] if a else '.'
    if cmd == 'realign':
        realign(root)
        for dp, dn, fn in os.walk(root):   # submodules are their own repos
            if '.git' in fn and dp != root:
                realign(dp)
        return
    if cmd == 'fix':
        un = members(root, False)
        if un:
            print("unmapped keyword members, give each a name with --map old=new:", ", ".join(sorted(un)))
            sys.exit(1)
    sub_colon(root, cmd == 'fix')
    un = members(root, cmd == 'fix')
    if un:
        print("unmapped keyword members (need --map old=new):", ", ".join(sorted(un)))


if __name__ == '__main__':
    main()
