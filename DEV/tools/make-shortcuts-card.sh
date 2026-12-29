#!/usr/bin/env bash
# DRAW-Shortcuts.md (the short card, written by hand: the keys worth knowing) -> DRAW-Shortcuts.pdf.
# Every key is in SHORTCUTS.md. Needs pandoc and Chrome or Chromium.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1   # repo root (script lives in DEV/tools/)

OUT_MD="DRAW-Shortcuts.md"
OUT_PDF="DRAW-Shortcuts.pdf"
CSS="DEV/tools/shortcuts-card.css"
[ -f "$OUT_MD" ] || { echo "make-shortcuts-card: $OUT_MD not found"; exit 1; }

# --- Render PDF (pandoc -> HTML -> headless Chrome) ---
CHROME=""
for c in google-chrome google-chrome-stable chromium chromium-browser; do command -v "$c" >/dev/null && { CHROME="$c"; break; }; done
if command -v pandoc >/dev/null && [ -n "$CHROME" ]; then
  TMPHTML="$(mktemp --suffix=.html)"
  # --embed-resources inlines the CSS so headless Chrome (rendering file:///tmp/…)
  # doesn't try to resolve the stylesheet relative to /tmp and 404.
  pandoc "$OUT_MD" -f gfm -t html5 --standalone --embed-resources \
    --metadata title="DRAW Shortcuts" ${CSS:+-c "$CSS"} -o "$TMPHTML"
  "$CHROME" --headless=new --disable-gpu --no-sandbox --no-pdf-header-footer \
    --print-to-pdf="$OUT_PDF" "file://$TMPHTML" >/dev/null 2>&1 \
    || "$CHROME" --headless --disable-gpu --no-sandbox --print-to-pdf="$OUT_PDF" "file://$TMPHTML" >/dev/null 2>&1
  rm -f "$TMPHTML"
  if [ -s "$OUT_PDF" ]; then
    echo "make-shortcuts-card: wrote $OUT_PDF ($(du -h "$OUT_PDF" | cut -f1))"
  else
    echo "make-shortcuts-card: PDF render failed"; exit 1
  fi
else
  echo "make-shortcuts-card: needs pandoc and Chrome or Chromium"; exit 1
fi
