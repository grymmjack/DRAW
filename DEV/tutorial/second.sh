#!/bin/bash
# The DRAW a film's DRAW opens beside itself (THEME EDIT's EDIT button): the film starts its own DRAW under this
# script's name, so DRAW starts this. It adds what an --option would not hand on: a dump of its own, the palette.
exec "$FILM_BIN" --option "DOCK_DUMP=$HOME/dump2.txt" --option HELP_CARD_ENABLED=FALSE --option TOOLTIPS_DISABLED=TRUE ${FILM_PALETTE:+--palette "$FILM_PALETTE"} "$@"
