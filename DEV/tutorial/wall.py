#!/usr/bin/env python3
"""The last picture of every finished film, as one wall of 2560 x 1440 (episode 11.16).
uv run -q --with pillow python DEV/tutorial/wall.py "FOLDER OF THE PLAYLISTS" OUT.png"""
import glob, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageStat


def last(f):
    """The canvas at the end of a film, before the card WHAT'S NEXT."""
    secs = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout)
    r = subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-ss', str(secs - 24), '-i', f, '-vf', 'fps=1,scale=1280:720', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
    size = 1280 * 720 * 3; pics = [Image.frombytes('RGB', (1280, 720), r[i:i + size]) for i in range(0, len(r) - size + 1, size)]
    card = [max(ImageStat.Stat(p.crop((4, 480, 60, 640))).stddev) < 3 for p in pics]  # (where the tools are, a card is empty)
    n = next((i for i in range(len(pics)) if all(card[i:])), len(pics)); return pics[max(0, n - 2)].crop((178, 40, 1016, 648))


films = glob.glob(os.path.join(sys.argv[1], "[0-9]*", "*.mp4"))
films.sort(key=lambda f: (int(os.path.basename(os.path.dirname(f)).split()[0]), [int(v) for v in re.findall(r'\d+', os.path.basename(f).split(' - ')[0])]))
with ThreadPoolExecutor(4) as ex: pics = list(ex.map(last, films))
cols = next(c for c in range(4, 40) if -(-len(pics) // c) * (2560 / c * 608 / 838) <= 1440); w = 2560 // cols; h = round(w * 608 / 838); rows = -(-len(pics) // cols)
wall = Image.new('RGB', (2560, 1440), '#14121c')
for i, p in enumerate(pics): wall.paste(p.resize((w - 4, h - 4), Image.LANCZOS), ((2560 - cols * w) // 2 + i % cols * w + 2, (1440 - rows * h) // 2 + i // cols * h + 2))
wall.save(sys.argv[2]); print(len(pics), 'films,', cols, 'x', rows)
