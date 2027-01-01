#!/usr/bin/env python3
"""Make the manual's code layer chapters from the pages in SAMPLES/CODE-LAYERS.

    SAMPLES/CODE-LAYERS/README.md -> docs/MANUAL/23-code-layers.md
    SAMPLES/CODE-LAYERS/FORMS.md  -> docs/MANUAL/24-code-layer-forms.md

The SAMPLES pages are the ones to edit; run this afterwards (from anywhere).
Only the title, the intro line, the footer and the links change.

    DEV/code-layers/sync-manual.py           write both chapters
    DEV/code-layers/sync-manual.py --check   exit 1 if a chapter is out of date
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "SAMPLES" / "CODE-LAYERS"
MAN = ROOT / "docs" / "MANUAL"

CH23 = "23-code-layers.md"
CH24 = "24-code-layer-forms.md"

CHAPTERS = [
    dict(
        src="README.md", out=CH23,
        title="# Code Layers",
        head="# Chapter 23 — 🧩 Code Layers\n\n"
             "> 🎯 **Goal:** Make layers that draw themselves. A code layer's picture comes from\n"
             "> a small QB64-PE program: edit the program, save it, and the layer redraws.",
        intro=("This folder holds samples to try. This page explains everything about code layers:",
               "DRAW ships samples to try in `SAMPLES/CODE-LAYERS` (the same text is its `README.md`).\n"
               "This chapter explains everything about code layers:"),
        foot=("Back to the [DRAW manual](../../docs/MANUAL.md) ·\n"
              "[Chapter 4 — Layers](../../docs/MANUAL/04-layers.md#code-layers)",
              "See also: [Chapter 4 — Layers](04-layers.md#code-layers) · "
              "[Chapter 12 — Settings](12-settings.md)\n\n"
              "➡️ Next: [Chapter 24 — Code Layer Forms](24-code-layer-forms.md)"),
    ),
    dict(
        src="FORMS.md", out=CH24,
        title="# Code Layer Forms",
        head="# Chapter 24 — 🧾 Code Layer Forms\n\n"
             "> 🎯 **Goal:** Give a code layer controls of its own. Write its form in HTML and\n"
             "> CSS, and read each value in your QB64-PE program by name.",
        intro=("The code layers themselves (writing a program, directives, the\n"
               "values DRAW passes, refresh, saving) are in the [Code Layers](README.md) page.",
               "The code layers themselves (writing a program, directives, the\n"
               "values DRAW passes, refresh, saving) are in [Chapter 23 — Code Layers](23-code-layers.md).\n"
               "The text is also `SAMPLES/CODE-LAYERS/FORMS.md`, beside the samples."),
        foot=("Back to [Code Layers](README.md)",
              "See also: [Chapter 23 — Code Layers](23-code-layers.md)\n\n"
              "➡️ Next: [Chapter 25 — Vector Layers](25-vector-layers.md)"),
    ),
]

# Links, in order: a SAMPLES page -> its chapter, a manual path -> a sibling path.
LINKS = [
    (r"\]\(README\.md(#[^)]*)?\)", lambda m: "](" + CH23 + (m.group(1) or "") + ")"),
    (r"\]\(FORMS\.md(#[^)]*)?\)", lambda m: "](" + CH24 + (m.group(1) or "") + ")"),
    (r"\]\(\.\./\.\./docs/MANUAL/", lambda m: "]("),
    (r"\]\(\.\./\.\./docs/MANUAL\.md", lambda m: "](../MANUAL.md"),
    (r"\]\(BALLDROP\.md\)", lambda m: "](../../SAMPLES/CODE-LAYERS/BALLDROP.md)"),
    (r'src="\.\./\.\./docs/MANUAL/', lambda m: 'src="'),  # the play button of DEV/video-links.py
]


def once(text, old, new, what):
    n = text.count(old)
    if n != 1:
        sys.exit(f"sync-manual: {what} found {n} times (want 1) - update the script")
    return text.replace(old, new)


def build(ch):
    text = (SRC / ch["src"]).read_text(encoding="utf-8")
    if not text.startswith(ch["title"] + "\n"):
        sys.exit(f"sync-manual: {ch['src']} does not start with '{ch['title']}'")
    text = ch["head"] + text[len(ch["title"]):]
    text = once(text, ch["intro"][0], ch["intro"][1], f"{ch['src']} intro")
    text = once(text, ch["foot"][0], ch["foot"][1], f"{ch['src']} footer")
    for pat, fn in LINKS:
        text = re.sub(pat, fn, text)
    left = re.findall(r"\]\((?:\.\./(?!\.\./SAMPLES/)|[A-Z][A-Z-]*/)[^)]*\)", text)
    if left:
        sys.exit(f"sync-manual: {ch['out']} would keep links into SAMPLES: {left[:5]}")
    return text


def main():
    check = "--check" in sys.argv[1:]
    stale = []
    for ch in CHAPTERS:
        text = build(ch)
        out = MAN / ch["out"]
        old = out.read_text(encoding="utf-8") if out.exists() else None
        if old == text:
            print(f"{ch['out']}: up to date")
            continue
        if check:
            stale.append(ch["out"])
            print(f"{ch['out']}: OUT OF DATE - run DEV/code-layers/sync-manual.py")
        else:
            out.write_text(text, encoding="utf-8")
            print(f"{ch['out']}: written from SAMPLES/CODE-LAYERS/{ch['src']}")
    sys.exit(1 if stale else 0)


if __name__ == "__main__":
    main()
