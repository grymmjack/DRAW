---
name: announce-release
description: Write the announcement posts of a DRAW release, ready to paste - Reddit, the QB64PE forum (BBCode), Discord (general, and one post per topic such as text art or QB64-PE code) and others on request. Interviews Rick first about what to announce, where and for whom, then writes one file per place into PLANS/ANNOUNCE-X.Y.Z/ with a picture for each. Use when Rick says "/announce-release", "announce the release", "write the posts", "make a Discord / Reddit / forum post about DRAW", or after /create-release is done.
---

# Announce a DRAW release

Outcome: `PLANS/ANNOUNCE-X.Y.Z/` with one ready-to-paste file per place, a picture for each, every link and
length checked. **Rick posts them. Never post anything yourself.**

Argument (optional): the version (default: the latest release), a place, or a topic ("discord, text art").
If Rick already said place and topic in the request, skip the questions that answers and write.

## 1. Gather the facts (before asking anything)

- `gh release view vX.Y.Z --json name,body,url,isDraft,assets`: it must be out, with its downloads.
- Its section in `CHANGELOG.md`, and `PLANS/RELEASE-X.Y.Z-NOTES.md` if there is one.
- Pictures: `docs/releases/X.Y.Z/`. Films and playlists: `docs/MANUAL/29-video-manual.md`.
- The posts of the last release, `PLANS/ANNOUNCE-*/`: their tone is what Rick liked. Do not repeat their news.

## 2. Interview Rick

Use AskUserQuestion, one call of up to four questions. Fill the options from step 1 with real features, the
recommended one first. Ask:

1. **Lead** (one answer): which one thing should people remember?
2. **Also in it** (several): the next strongest features, grouped by who cares about them.
3. **Where** (several): Reddit, QB64PE forum, Discord general, Discord topic posts, something else.
4. **Topic posts** (several): text art (ANSI, PETSCII, Unicode, teletext), BBS (ANSI, RIPscrip, ansimation, modem;
   r/bbs), QB64-PE code, pixel art and animation, old computers, 3D and vector.

Then one follow-up call only for what is still open: something to thank people for or ask them (testers, feedback,
a known problem), a picture of Rick's own to use, which subreddit. "You pick" means: take the recommendation.

## 3. Write

One file per place. Names: `reddit.md`, `reddit-<subreddit>.md`, `qb64pe-forum.txt`, `discord.md`, `discord-<topic>.md`.

| Place | Format | Limits and habits |
|---|---|---|
| Reddit | Markdown. First line `**Title:** ...`, then `---`, then the text | Title up to 300 characters, plain, no hype. Says what DRAW is: most readers have never seen it. Ends with a question or an invitation. A topic subreddit gets a post of its own about its topic only, with a question its readers can answer; tell Rick to look at its rules on own projects first |
| QB64PE forum | MyBB BBCode: `[b] [list] [*] [url=] [img] [size=large]`. First line `Subject: ...` | Programmers first, art second. Pictures by their `raw.githubusercontent.com/.../main/` address, so they must be pushed to main |
| Discord | Discord Markdown: `#`, `**bold**`, `- `, code blocks with `vb` | Free account: **2000 characters**, 10 MB a file. Aim for 900 - 1500. Put links in `<...>` so that they get no preview, and leave **one** bare: the film or playlist that should show. A masked link is `[text](<https://...>)` |
| Others | Ask for the limit, or look it up | Mastodon 500, Bluesky 300 characters |

Each post:

- opens with what it is and why this reader would care, in the reader's own words (a C64 fan: `.seq`, charset;
  a programmer: `LINE`, `BSAVE`). Short lines, one idea each. In Discord one emoji per line at most.
- has the release page, and where they fit the manual, the cheatsheet
  (`https://grymmjack.github.io/DRAW/cheatsheet.html`) and the video manual.
- says that DRAW is free, open source (MIT) and written in QB64-PE, where readers may not know it.
- says openly that the films were scripted and filmed by Claude, an AI, whenever it mentions them.
- is in Rick's voice ("I've been building DRAW"). No "revolutionary", no "excited to announce".

**Only true things.** Every feature, number and file type comes from the changelog or the manual: look it up, and
count films and themes again. If it is not in the released version, it does not go in.

**Code in a post is code that ran.** Save the example to the scratchpad, compile it, and for a code layer run it
through the *released* DRAW too. A throwaway profile has no compiler set, and without one the layer is silently
empty [Linux, 2027-01-01]:

```bash
DEV/offdraw.sh ./DRAW.run x.draw.bas --option CODE_QB64PE=$HOME/git/qb64pe/qb64pe --export out.png
```

Look at the picture that comes out. Put the tested file into the post with `cat`, do not type it again.

## 4. A picture for each post

Pick one from `docs/releases/X.Y.Z/` that shows what this post is about, and look at it first. For a topic post whose
picture is missing, put one together from frames of the films (`ffmpeg -ss T -i FILM -frames:v 1`, crop, label with
`magick`), and save it there. Real screens of DRAW only, no mockups, nothing personal of Rick's in them.

## 5. Check

```bash
python3 .claude/skills/announce-release/scripts/check-posts.py PLANS/ANNOUNCE-X.Y.Z
```

It checks the lengths, opens every link, and counts Discord's bare links. Fix all it names. Then read each post once
as its reader.

## 6. Hand over

- In chat: each **new** post in a code block to copy (four backticks if it has a code block in it), with one line
  "Written for: ...", and which picture to attach. Send the pictures with SendUserFile.
- Commit the folder and new pictures (explicit paths). Forum pictures have to be on `main` before Rick posts.
- When Rick says it is posted, note that in `HANDOFF.md`. Offer to answer bug reports that come back from it.
