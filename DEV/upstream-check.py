#!/usr/bin/env python3
"""Check DEV/UPSTREAM.md (what DRAW does differently from upstream) against reality.

  DEV/upstream-check.py [--online] [--vendor] [--qb64pe DIR]

Always:    every `file:text` in the register is still there, in DRAW and in the QB64-PE
           source; the compiler is the tag CI pins, with no local edits; no QB64-PE issue
           is named in our code without being in the register; the links lead somewhere.
--online:  newer releases of what we use, and the state of each upstream issue (needs gh).
--vendor:  pull RmlUi and libmypaint again into a temp folder and compare (needs the network
           and ~/git/_ext/libmypaint).
--qb64pe:  the QB64-PE source to check (default ~/git/qb64pe): point it at a new release.

Exit 1 = something to look at. Changes nothing.
"""
import argparse, pathlib, re, shutil, subprocess, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
DOC = ROOT / "DEV/UPSTREAM.md"
ANCHOR = re.compile(r"`([\w./-]+?(?:\.\w+|Makefile)):([^`]+)`")
ISSUE = re.compile(r"QB64(?:-?PE)\s?#(\d+)", re.I)
bad = 0


def say(mark, text):
    global bad
    bad += mark == "LOOK"
    print(f"  {mark:4}  {text}")


def run(*cmd, cwd=None):
    r = subprocess.run(cmd, cwd=cwd, text=True, capture_output=True)
    return r.returncode, r.stdout.strip(), r.stderr.strip()


def rows(doc):
    """(name, line) for each table row; the name is the first cell."""
    for line in doc.splitlines():
        if line.startswith("| ") and not line.startswith(("| ID |", "| Library |")):
            yield line.split("|")[1].strip(" `"), line


def check_anchors(doc, qb):
    print("Register against the sources")
    n = 0
    for name, line in rows(doc):
        for path, text in ANCHOR.findall(line):
            n += 1
            theirs = path.startswith("qb64pe/")
            f = qb / path[7:] if theirs else ROOT / path
            if f.is_file() and text in f.read_text(errors="replace"):
                continue
            what = "gone" if f.is_file() else "file missing"
            say("LOOK", f"{name}: {'QB64-PE changed' if theirs else 'our code changed'}: {what}: {path}: {text}")
    say("ok", f"{n} places looked up")


def check_links(doc, pin):
    print("Links in the register")
    links = re.findall(r"\]\(([^)]+)\)", doc)
    for link in links:
        if not link.startswith("http") and not (DOC.parent / link).exists():
            say("LOOK", f"no such file: {link}")
    for tag in sorted(set(re.findall(r"QB64pe/blob/([^/]+)/", doc)) - {pin}):
        say("LOOK", f"links to QB64-PE's source are for {tag}, we build with {pin}")
    say("ok", f"{len(links)} links (web pages not opened)")


def check_compiler(qb):
    print(f"Compiler ({qb})")
    ci = (ROOT / ".github/workflows/build-release.yml").read_text()
    pin = re.search(r"QB64PE_BRANCH:\s*(\S+)", ci).group(1)
    _, tag, _ = run("git", "describe", "--tags", cwd=qb)
    say("ok" if tag == pin else "LOOK", f"source is {tag or 'not a git checkout'}, CI builds with {pin}")
    _, edits, _ = run("git", "status", "--porcelain", "--untracked-files=no", cwd=qb)
    say("LOOK" if edits else "ok", f"local edits:\n{edits}" if edits else "no local edits")
    return pin


def check_unlisted(doc):
    print("QB64-PE issues named in our code")
    known = set(ISSUE.findall(doc))
    _, files, _ = run("git", "ls-files", "--recurse-submodules", "*.BM", "*.BI", "*.BAS", "*.h", "*.cpp", "*.sh", "*.py",
                      "*.yml", "Makefile", cwd=ROOT)
    found = {}
    for f in files.splitlines():
        if "/rmlui/" in f or f.startswith((".claude/", "native/mypaint/")) or not (ROOT / f).is_file():
            continue
        for num in ISSUE.findall((ROOT / f).read_text(errors="replace")):
            found.setdefault(num, f)
    for num in sorted(set(found) - known, key=int):
        say("LOOK", f"#{num} in {found[num]} is not in the register")
    say("ok", f"{len(found)} issues named")


def check_online(doc, pin):
    print("Upstream now")
    pins = {"QB64-Phoenix-Edition/QB64pe": pin, "mikke89/RmlUi": "6.3", "mypaint/libmypaint": "v1.6.1"}
    for lib in ("RmlUi", "libmypaint"):   # the pin as the register has it
        line = next(l for n, l in rows(doc) if f"[{lib}]" in n)
        repo = next(r for r in pins if r.endswith(lib))
        pins[repo] = line.split("|")[2].strip().split()[0].rstrip(",:")
    for repo, ours in pins.items():
        code, tag, err = run("gh", "api", f"repos/{repo}/releases/latest", "--jq", ".tag_name")
        if code:
            say("LOOK", f"{repo}: could not ask: {err[:80]}")
        else:
            say("ok" if tag == ours else "LOOK", f"{repo}: we have {ours}, latest is {tag}")
    for name, line in rows(doc):
        waiting = line.split("|")[-2].strip().startswith("waiting")
        for num in ISSUE.findall(line):
            code, state, err = run("gh", "api", f"repos/QB64-Phoenix-Edition/QB64pe/issues/{num}", "--jq", ".state")
            if code:
                say("LOOK", f"{name}: #{num}: could not ask: {err[:80]}")
            else:
                say("LOOK" if waiting and state == "closed" else "ok",
                    f"{name}: #{num} is {state}" + (" - can ours be removed?" if waiting and state == "closed" else ""))


def check_vendor():
    print("Vendored libraries, pulled again")
    with tempfile.TemporaryDirectory() as t:
        t = pathlib.Path(t)
        (t / "DEV/mypaint").mkdir(parents=True); (t / "native").mkdir(); (t / "ux").mkdir()
        for f in ("vendor.sh", "patch.py"):
            shutil.copy(ROOT / "DEV/mypaint" / f, t / "DEV/mypaint")
        ux = ROOT / "includes/QB64_GJ_LIB/UX/native"
        for f in ("vendor.sh", "patch.py"):
            if (ux / f).exists():
                shutil.copy(ux / f, t / "ux")
        for name, script, new, old in (("libmypaint", "DEV/mypaint/vendor.sh", "native/mypaint", ROOT / "native/mypaint"),
                                       ("RmlUi", "ux/vendor.sh", "ux/rmlui", ux / "rmlui")):
            code, out, err = run("bash", str(t / script))
            if code:
                say("LOOK", f"{name}: its script failed: {(err or out)[-300:]}")
                continue
            # libmypaint's generated headers name their include guard after the folder they were made in
            code, out, err = run("diff", "-rq", "-I", "_GEN_H$", str(t / new), str(old))
            say("LOOK" if code else "ok", f"{name}: differs from git:\n{out or err}" if code else f"{name}: same as in git")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--online", action="store_true")
    ap.add_argument("--vendor", action="store_true")
    ap.add_argument("--qb64pe", type=pathlib.Path, default=pathlib.Path.home() / "git/qb64pe")
    a = ap.parse_args()
    qb = a.qb64pe.expanduser()
    if not (qb / "internal/c").is_dir():
        sys.exit(f"no QB64-PE source at {qb} (use --qb64pe DIR)")
    doc = DOC.read_text()
    check_anchors(doc, qb)
    pin = check_compiler(qb)
    check_links(doc, pin)
    check_unlisted(doc)
    if a.online:
        check_online(doc, pin)
    if a.vendor:
        check_vendor()
    print(f"\n{bad} to look at" if bad else "\nAll as DEV/UPSTREAM.md says")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
