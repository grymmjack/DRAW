---
name: make-shortcuts-card
description: Bring the short DRAW shortcuts card up to date (DRAW-Shortcuts.md, written by hand) and build its PDF (DRAW-Shortcuts.pdf). Use for "/make-shortcuts-card", "make the shortcuts cheat sheet", "build the shortcuts PDF".
---

# Make the shortcuts card

`DRAW-Shortcuts.md` is the card a user prints: the keys worth knowing, about two pages. It is written by hand.
`SHORTCUTS.md` has every key and is the source: a key on the card must say the same there.

1. Compare the card with `SHORTCUTS.md` (`git log -p -- SHORTCUTS.md` since the card's last commit). Correct what
   changed. Keep it short: a new key goes on it only when most users would want it.
2. `./DEV/tools/make-shortcuts-card.sh` writes `DRAW-Shortcuts.pdf` (pandoc + headless Chrome, styled by
   `DEV/tools/shortcuts-card.css`).
3. Look at every page: `pdftoppm -r 90 -png DRAW-Shortcuts.pdf <scratchpad>/card`. No table cut in two, key badges
   readable.
4. Commit the `.md` and the `.pdf` together.
