#!/usr/bin/env python3
"""The free photographs and screenshots of SAMPLES/COLOR-TEST/PHOTOS, from Wikimedia Commons:
   python3 DEV/samples/fetch-photos.py        fetches what is missing and writes CREDITS.md
photos.txt beside this file lists them: NAME | what it is good for | the file's title on Commons
(*NAME: in the repository; the others only come with this script)"""
import html, json, pathlib, re, subprocess, sys, time, urllib.error, urllib.parse, urllib.request
HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[1] / "SAMPLES/COLOR-TEST/PHOTOS"
UA = {"User-Agent": "sample-image-fetch/1.0"}
FREE = re.compile(r"^(CC0|Public domain|PD|CC BY(-SA)? [\d.]+|L?GPL|MIT|BSD)", re.I)

def get(url):
    for t in range(5):
        time.sleep(1.5)                                  # (Commons asks for slow, single requests)
        try: return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60).read()
        except urllib.error.HTTPError as e:
            if e.code != 429 and e.code < 500: raise
            time.sleep(min(60, int(e.headers.get("Retry-After") or 10)))
    raise OSError("no answer: " + url)

def text(m, k): return " ".join(html.unescape(re.sub("<[^>]+>", "", m.get(k, {}).get("value", ""))).split())

OUT.mkdir(parents=True, exist_ok=True); rows, bad = ([], []), 0
L = [[c.strip() for c in l.split("|")] for l in (HERE / "photos.txt").read_text().splitlines() if l.strip() and l[0] != "#"]
for i in range(0, len(L), 20):
    part = L[i:i + 20]
    q = dict(action="query", format="json", formatversion=2, redirects=1, prop="imageinfo", iiurlwidth=1280, iiprop="url|size|mime|extmetadata",
             titles="|".join("File:" + t for _, _, t in part))
    d = json.loads(get("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(q)))["query"]
    was = {n["to"]: n["from"] for k in ("normalized", "redirects") for n in d.get(k, [])}
    info = {was.get(p["title"], p["title"]): p for p in d["pages"]}
    for name, use, title in part:
        ours = name[0] == "*"; name = name.lstrip("*")
        p = info.get("File:" + title, {})
        if not p.get("imageinfo"): print("NOT FOUND", title); bad += 1; continue
        n = p["imageinfo"][0]; m = n["extmetadata"]; lic = text(m, "LicenseShortName")
        if not FREE.match(lic): print("NOT FREE", title, lic); bad += 1; continue
        url = n.get("thumburl") if n["width"] > 1280 or "svg" in n["mime"] else n["url"]
        f = OUT / (name + (".jpg" if url.split("?")[0].lower().endswith((".jpg", ".jpeg")) else ".png"))
        if not f.exists():
            b = get(url)
            if not b.startswith((b"\xff\xd8", b"\x89PNG")): print("NOT A PICTURE", title); bad += 1; continue
            f.write_bytes(b)
            if "svg" in n["mime"]: subprocess.run(["magick", f, "-background", "white", "-alpha", "remove", "-alpha", "off", f], check=True) # (a drawing: onto white paper)
        rows[not ours].append(f"| {f.name} | {use} | {text(m, 'Artist') or '-'} | {lic} | [page]({n['descriptionurl']}) |"); print("ok", f.name, lic, flush=True)
(OUT / "CREDITS.md").write_text("# Free photographs and screenshots\n\nFrom Wikimedia Commons, made smaller (1280 px wide at most); the drawings are on white, the rest\nis unchanged. Each keeps its own license:\n"
    "credit the author when you publish work made from one that is CC BY / CC BY-SA, and share that work alike for\nCC BY-SA. Program screenshots are under the program's license.\n\n"
    + "\n".join(f"## {h}\n\n| File | Good for | Author | License | Source |\n|---|---|---|---|---|\n" + "\n".join(r) + "\n"
    for h, r in zip(("Here with DRAW", "Fetched by `DEV/samples/fetch-photos.py`"), rows)))
print(len(rows[0]) + len(rows[1]), "pictures,", bad, "problems"); sys.exit(bad > 0)
