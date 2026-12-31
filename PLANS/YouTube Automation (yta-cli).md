# YouTube Automation (yta-cli)

Next can we look at a YouTube automation - creation of Playlist (Claude's own DRAW Video Manual) - be honest about the AI part of it, in my channel on https://youtube.com/grymmjack (I have a google project and YT API key and so on already), and then batch upload, descriptions, titles, timelines for TOC table of contents interest, and linking to them from the PDF manual and MD manuals in the repo as well as GitHub wiki embeds or links to videos with thumbnails, etc. 

Basically a living breathing tutorial automation for walkthroughs that you make, and I Make - multiple playlist support, the one you maintain with your own stuff that you've done passed few hours/day and stuff I make on top to elaborate on it. With my own playlists like DRAWing textmode art with DRAW, etc. things of that nature - a registration hook, a creation of a playlist, a CLI tool is all we need with the ability to know what's hooked in and what isn't, etc. 

Repo (create new private (will later change to public once proven)) grymmjack/yta-cli

This can be used for any of my projects, etc.

Common things that I'd like:

- Automatic contents with time stamps
- Automatic description footers based on a configuration for playlist
- Progress bar, time estimates
- Multiple output formats (table, text, csv, json)
- Multiple input formats (cli, markdown, json)
- Batch mode with dashboard
- Global updates to description headers, and footers, for playlist videos
- Not requiring IDs for objects like channels, videos, playlists - human friendly
- Simple setup and cross-platform Linux, MacOS, Windows
- Good documentation
- AI Friendly:
    - with a skill
      - "create an unlisted video about x and upload it to my channel y"
      - "upload (FQPN) to my (YT|youtube|yt chan|channel|chan) into my (name) playlist"
      - etc.

End goal like this:

## YTA-CLI


```sh
# yta [enter] shows (in colors):
# yta (YouTube Automation) CLI vX.Y.Z MM/DD/YYYY
# by Claude and grymmjack (grymmjack@gmail.com)
#
# Usage: yta [command] [parameters] ...
#
# yta
# 
#   setup     - Wizard driven first time setup
#   config    - Manage configuration - list, view, update, remove
#   auth      - Authentication (login / logout / service)
#
#   upload    - Upload a video and optionally append to a playlist
#
#   playlist  - list, create, update, delete, make-private, make-public, make-unlisted
#               - update includes the playlist native properties but also
#               - video order in the playlist itself, so they are ordered properly.
#
#   video     - list, create, update, delete, make-private, make-public, make-unlisted
#
#   describe  - create a table of contents with timestamps, possibly text script from
#               a given video - extract/find timestamps 
#               better if automatically passed in as part of description but can
#               also be used to unify and sanitize to make correct for YouTube
#
#   web-ui    - open and serve web interface on --port 
#               full parity with the CLI 
#
#   help      - after every command explains the command
#

# cli wizard setup a channel with auth/API key, etc.
# explain to user they need a key, how to auth/setup etc.
yta setup \ 
  --channel grymmjack

# auth stuff
yta auth [login|logout|service] \
  --channel grymmjack

# create a playlist
yta playlist create \
  --channel grymmjack
  --title "Claude's own DRAW Video Manual" \
  --description "DRAW is a multi-format graphics art editor: RASTER, VECTOR, ANSI, ASCII, PETSCII, UNICODE, TELETEXT, which can export to retro computing formats and QB64 PE source code!\n\nGet DRAW for Linux, MacOS and Windows:\nhttps://github.com/grymmjack/DRAW/releases/latest\n\nFull Tutorial Playlist: https://youtube.com/grymmjack/playlist/whatever\n\nGet QB64PE: https://www.qb64phoenix.com\n\nThanks for watching!" \
  --visibility='public'

# modify a playlist

# upload a video and append to a playlist
yta upload \
  --channel grymmjack \
  --append-to-playlist "Claude's own DRAW Video Manual" \
  --title "BASICS 01 What is DRAW?" \
  --description "What DRAW is for, Pixel art and layers, Old computers, Animation, Your art as a program\n\nWHAT YOU WILL LEARN:\n- MM:SS Topic\n...(more topics)\nGet DRAW for Linux, MacOS and Windows:\nhttps://github.com/grymmjack/DRAW/releases/latest\n\nFull Tutorial Playlist: https://youtube.com/grymmjack/playlist/whatever\n\nGet QB64PE: https://www.qb64phoenix.com\n\nThanks for watching!" \
  --visibility='public' \

# upload a video unlisted
yta upload \
  --channel grymmjack \
  --visibility='unlisted' \
  --title "Some title about something disposable" \
  --desciprtion "This is a thing I want to share"
```
