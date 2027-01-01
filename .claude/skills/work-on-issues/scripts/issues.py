#!/usr/bin/env python3
"""What waits in DRAW's issue tracker. Reads only (gh).
  issues.py           a line for each open issue, pull request and discussion: who waits for whom, for how long
  issues.py 172       one issue in full, its pictures downloaded into DIR (--out DIR, default ./issue-172)
Exit code: how many wait for an answer from us."""
import json, os, re, subprocess, sys
from datetime import datetime, timezone
REPO, US = 'grymmjack/DRAW', {'grymmjack'}
Q = '''query($o:String!,$n:String!){repository(owner:$o,name:$n){
 issues(states:OPEN,first:100,orderBy:{field:CREATED_AT,direction:ASC}){nodes{...I labels(first:20){nodes{name}}}}
 pullRequests(states:OPEN,first:50){nodes{...P}}
 discussions(first:50,orderBy:{field:UPDATED_AT,direction:DESC}){nodes{number title createdAt closed author{login} comments(last:1){nodes{author{login} createdAt}}}}}}
fragment I on Issue{number title createdAt author{login} comments(last:1){nodes{author{login} createdAt}}}
fragment P on PullRequest{number title createdAt author{login} comments(last:1){nodes{author{login} createdAt}}}'''


def gh(*a): return subprocess.run(['gh', *a], capture_output=True, text=True, check=True).stdout


def days(t): return (datetime.now(timezone.utc) - datetime.fromisoformat(t.replace('Z', '+00:00'))).days


def board():
    o, n = REPO.split('/'); r = json.loads(gh('api', 'graphql', '-f', 'query=' + Q, '-f', 'o=' + o, '-f', 'n=' + n))['data']['repository']; waits = 0
    for kind, key in (('issue', 'issues'), ('pull request', 'pullRequests'), ('discussion', 'discussions')):
        for i in r[key]['nodes']:
            if i.get('closed'): continue
            who = (i['author'] or {}).get('login', '?'); last = (i['comments']['nodes'] or [None])[-1]
            by = ((last or {}).get('author') or {}).get('login', who) if last else who; since = days((last or i)['createdAt'])
            if kind == 'discussion' and who in US and by in US: continue
            ours = by not in US; waits += ours
            lab = ', '.join(l['name'] for l in i.get('labels', {}).get('nodes', []))
            print(f"{'ANSWER' if ours else 'theirs' if who not in US else 'own   '}  {kind} #{i['number']}  {i['title']}\n        by {who}, opened {days(i['createdAt'])} d ago, last word {by} {since} d ago{'  [' + lab + ']' if lab else ''}")
    print(f'{waits} wait for an answer from us'); return waits


def one(num, out):
    d = json.loads(gh('issue', 'view', num, '-R', REPO, '--json', 'number,title,author,body,createdAt,labels,comments,state,url'))
    print(f"#{d['number']} {d['title']}  ({d['state']}, {d['author']['login']}, {d['createdAt'][:10]}) {[l['name'] for l in d['labels']]}\n{d['url']}\n\n{d['body']}")
    text = d['body']
    for c in d['comments']: print(f"\n--- {c['author']['login']} {c['createdAt'][:16]}\n{c['body']}"); text += c['body']
    pics = dict.fromkeys(re.findall(r'https://github\.com/user-attachments/assets/[0-9a-f-]+', text))
    if not pics: return
    os.makedirs(out, exist_ok=True); tok = gh('auth', 'token').strip()
    for i, u in enumerate(pics, 1):  # (the token on stdin: not in the process list)
        subprocess.run(['curl', '-sL', '-K', '-', '-o', f'{out}/{i}', u], input=f'header = "Authorization: token {tok}"\n', text=True, check=True)
        k = subprocess.run(['file', '-b', '--extension', f'{out}/{i}'], capture_output=True, text=True).stdout.strip().split('/')[0]
        k = k if re.fullmatch(r'\w+', k) else 'bin'; os.replace(f'{out}/{i}', f'{out}/{i}.{k}'); print(f'picture: {out}/{i}.{k}')


a = sys.argv[1:]
if a and a[0].lstrip('#').isdigit(): n = a[0].lstrip('#'); one(n, a[a.index('--out') + 1] if '--out' in a else 'issue-' + n)
elif a: sys.exit(__doc__)
else: sys.exit(board())
