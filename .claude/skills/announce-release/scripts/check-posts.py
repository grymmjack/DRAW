#!/usr/bin/env python3
"""check-posts.py FOLDER - the posts of a release before they go out: lengths, links, Discord's previews. [any OS]

discord*.md: 2000 characters at most, one link without < >. reddit.md: a **Title:** line, 300 characters at most.
*.txt (forum): a Subject: line, every BBCode tag closed. Every link must answer. Exit code 1 when something is wrong."""
import glob, json, os, re, sys, urllib.parse, urllib.request

LINK = re.compile(r'https?://[^\s<>\[\])"\'`]+')


def answers(url):
    """'' or what is wrong. YouTube says 200 for films that are gone, so its oembed is asked."""
    ask = url
    if 'youtu.be/' in url or 'youtube.com/' in url: ask = 'https://www.youtube.com/oembed?format=json&url=' + urllib.parse.quote(url.split('&t=')[0], safe='')
    try:
        with urllib.request.urlopen(urllib.request.Request(ask, headers={'User-Agent': 'Mozilla/5.0'}), timeout=25) as r:
            if ask != url: json.load(r)
            return ''
    except Exception as e: return str(e)


def check(path):
    t = open(path, encoding='utf-8').read().strip(); name = os.path.basename(path); bad = []; n = len(t.encode('utf-16-le')) // 2  # (Discord counts an emoji as two)
    if name.startswith('discord'):
        if n > 2000: bad.append(f'{n} characters, a free account has 2000')
        prose = re.sub(r'```.*?```', '', t, flags=re.S); bare = [u for u in LINK.findall(re.sub(r'<https?://[^>]*>', '', prose))]
        if len(bare) != 1: bad.append(f'{len(bare)} links with a preview, should be one: {" ".join(bare)}')
        if t.count('```') % 2: bad.append('a code block is not closed')
    elif name.startswith('reddit'):
        m = re.match(r'\*\*Title:\*\* *(.+)', t)
        if not m: bad.append('no **Title:** in the first line')
        elif len(m[1]) > 300: bad.append(f'the title has {len(m[1])} characters, Reddit takes 300')
    elif name.endswith('.txt'):
        if not t.startswith('Subject: '): bad.append('no Subject: in the first line')
        for tag in ('b', 'i', 'list', 'url', 'img', 'size', 'code'):
            a, z = len(re.findall(rf'\[{tag}(?:=[^\]]*)?\]', t)), t.count(f'[/{tag}]')
            if a != z: bad.append(f'[{tag}] opened {a} times, closed {z} times')
    for u in sorted(set(LINK.findall(t))):
        why = answers(u.split('#')[0].rstrip('.,'))
        if why: bad.append(f'{u}: {why}')
    print(f'{"BAD" if bad else "ok ":3} {name}  {n} characters, {len(set(LINK.findall(t)))} links'); [print('    ' + b) for b in bad]
    return bool(bad)


posts = sorted(glob.glob(os.path.join(sys.argv[1], '*.md')) + glob.glob(os.path.join(sys.argv[1], '*.txt'))) if len(sys.argv) == 2 else []
if not posts: sys.exit(__doc__ if len(sys.argv) != 2 else 'no posts in ' + sys.argv[1])
sys.exit(1 if sum([check(p) for p in posts]) else 0)
