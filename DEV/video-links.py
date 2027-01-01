#!/usr/bin/env python3
"""Write the links to the video manual on YouTube into the .md pages.

    DEV/video-links.py            write them
    DEV/video-links.py --check    exit 1 if a page is out of date, or a film is in no chapter

docs/MANUAL/videos.json has every film and playlist with its address. It is made by
projects/draw/links.py of grymmjack/yta-cli. A film made again gets a new address: put
the new videos.json here and run this, then build the PDF and the wiki again.

A page says what it wants between two comments; what stands between them is written here:

    <!-- films: 2.03 2.04 -->        these films (01 to 25 are DRAW Basics)
    <!-- /films -->

    playlist 2 1     these playlists: 1 to 11, or all
    icon 2           only the button of a playlist, inside a line or a table
    film 11.08       only the button of a film
    table 2          every film of a playlist, with the chapters that link to it
    grid             a picture for each playlist
"""
import json
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
MANUAL = ROOT / "docs" / "MANUAL"
INDEX = "29-video-manual.md"
MARK = re.compile(r"<!-- films: ([^>]+?) -->(.*?)<!-- /films -->", re.S)
# what is taken by "films: 2.03 ..." - a list of numbers
NUMBERS = re.compile(r"[\d. ]+$")


def pages():
    names = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "-z", "--", "*.md", "*.MD"],
                           cwd=ROOT, capture_output=True, text=True, check=True).stdout.split("\0")
    for n in sorted(set(filter(None, names))):
        p = ROOT / n
        if p.is_file() and "<!-- films:" in (t := p.read_text(encoding="utf-8")):
            yield p, t


def main():
    check = "--check" in sys.argv[1:]
    data = json.loads((MANUAL / "videos.json").read_text(encoding="utf-8"))
    films = {f["key"]: f for f in data["films"]}
    lists = {p["key"]: p for p in data["playlists"]}
    todo = list(pages())

    # film -> the chapters that link to it
    where = {k: [] for k in films}
    for p, text in todo:
        if p.parent == MANUAL and p.name != INDEX:
            for m in MARK.finditer(text):
                for k in m[1].split() if NUMBERS.match(m[1]) else []:
                    if k in where and p.name not in where[k]:
                        where[k].append(p.name)

    def images(page):
        return pathlib.PurePath(os.path.relpath(MANUAL / "images", page.parent)).as_posix()

    def icon(page, url, title):
        title = title.replace('"', "&quot;")
        return (f'<a href="{url}" title="{title}"><img src="{images(page)}/youtube.png" alt="Video" height="14"></a>')

    def film(page, k):
        if k not in films:
            sys.exit(f"{page.relative_to(ROOT)}: no film {k}")
        f = films[k]
        return f"{icon(page, f['url'], f['title'])}&nbsp;[{f['title']}]({f['url']})"

    def playlist(page, k):
        if k not in lists:
            sys.exit(f"{page.relative_to(ROOT)}: no playlist {k}")
        return lists[k]

    def fill(page, what):
        kind, *rest = what.split()
        if NUMBERS.match(what):
            return "\n" + " · ".join(film(page, k) for k in what.split()) + "\n"
        if kind == "playlist":
            ls = [playlist(page, k) for k in rest]
            return "\n**Watch it:** " + " · ".join(
                f"{icon(page, p['url'], p['title'])}&nbsp;[{p['title']}]({p['url']})" for p in ls) + "\n"
        if kind == "icon":
            return " ".join(icon(page, p["url"], p["title"]) for p in (playlist(page, k) for k in rest))
        if kind == "film":
            for k in rest:
                film(page, k)
            return " ".join(icon(page, films[k]["url"], films[k]["title"]) for k in rest)
        if kind == "table":
            rows = ["", "", "| Film | Length | What it shows | Chapter |", "|---|---|---|---|"]
            for f in films.values():
                if f["playlist"] == rest[0]:
                    ch = ", ".join(f"[{int(c[:2])}]({c})" for c in where[f["key"]])
                    rows.append(f"| {film(page, f['key'])} | {f['length']} | {f['about']} | {ch} |")
            return "\n".join(rows) + "\n\n"
        if kind == "grid":
            out, wide = ["", "<table>"], 4
            ks = list(lists)
            for i in range(0, len(ks), wide):
                out.append("<tr>")
                for k in ks[i:i + wide]:
                    p = lists[k]
                    out.append(f'<td width="25%" align="center" valign="top"><a href="{p["url"]}"><img src="{images(page)}/playlist-{k}.jpg" '
                               f'alt="Playlist" width="200"><br>{p["title"]}</a></td>')
                out.append("</tr>")
            return "\n".join(out + ["</table>", ""])
        sys.exit(f"{page.relative_to(ROOT)}: films: {what}?")

    stale = 0
    for p, text in todo:
        if text.count("<!-- films:") != len(MARK.findall(text)):
            sys.exit(f"{p.relative_to(ROOT)}: a <!-- films: --> has no <!-- /films -->")
        new = MARK.sub(lambda m: f"<!-- films: {m[1]} -->{fill(p, m[1])}<!-- /films -->", text)
        if new != text:
            stale += 1
            print(f"{p.relative_to(ROOT)}: " + ("OUT OF DATE - run DEV/video-links.py" if check else "written"))
            if not check:
                p.write_text(new, encoding="utf-8")
    lost = [k for k, c in where.items() if not c]
    if lost:
        print("in no chapter:", *lost)
    print(f"{len(films)} films, {len(lists)} playlists, {len(todo)} pages")
    sys.exit(1 if lost or check and stale else 0)


if __name__ == "__main__":
    main()
