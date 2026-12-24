#!/bin/bash
# =============================================================================
# xwayland-scale.sh — QA test: [Linux, KDE on Wayland] Auto display scale when
# KWin's X11 apps "apply scaling themselves" (OUTPUT/SCREEN.BM
# SCREEN_xwayland_scale! / SCREEN_detect_display_scale%).
#
# KWin then gives X11 apps a desktop the largest screen scale times bigger (a 4K
# monitor beside a scale-2 iPad: 7680x4320) and sets Xft.dpi to 96 x that scale.
# DRAW must choose its scale for the desktop KWin shows (3840x2160 -> 4x) and draw
# it that many times bigger (8x) - before, it chose 4x for 7680x4320 and KWin
# showed it at half size (Rick 2026-12-20).
#
# Each case: a scratch Xvfb at 7680x4320 (-noreset: Xvfb resets when its last client
# leaves, which clears the resources) with Xft.dpi set (xrdb), DRAW started on
# it with a scratch HOME (factory config, Auto scale) and a log file, the
# environment of a KDE Wayland session faked (WAYLAND_DISPLAY, XDG_CURRENT_DESKTOP
# - QB64-PE forces GLFW's X11 platform, so the Wayland socket is never used),
# stopped as soon as the scale is logged:
#   - KDE, Xft.dpi 192 -> "Xwayland scale 2 ... -> 8x", kept (no "reducing scale"),
#     toolbar 2 (viewport px, as at 4x), window-drawn widgets doubled
#   - KDE, Xft.dpi 96 ("Scaled by the system") -> no Xwayland scale, 4x as before
#   - GNOME, Xft.dpi 192 -> left alone (not KDE)
# QA-OS: linux
# QA-LAUNCH: self   (it starts DRAW itself - on displays of its own)
# =============================================================================
info "=== Auto scale under KWin's Xwayland scaling (KDE Wayland) ==="
draw_quit; draw_settle

XW_DIR="$(mktemp -d /tmp/draw-qa-xwscale-XXXXXX)"
xw_case() { # LABEL DESKTOP DPI -> XW_LOG (the log's SCREEN_detect lines)
    local label="$1" desk="$2" dpi="$3" n xpid dpid t home log
    for n in $(seq 141 199); do [[ -e /tmp/.X11-unix/X$n || -e /tmp/.X$n-lock ]] || break; done
    Xvfb ":$n" -noreset -screen 0 7680x4320x24 -nolisten tcp >"$XW_DIR/xvfb-$n.log" 2>&1 &
    xpid=$!
    for t in $(seq 1 50); do [[ -e /tmp/.X11-unix/X$n ]] && break; sleep 0.1; done
    printf 'Xft.dpi: %s\n' "$dpi" | DISPLAY=":$n" xrdb -merge
    home="$XW_DIR/home-${label// /-}"; mkdir -p "$home"; log="$home/DRAW.log"
    ( cd "$DRAW_ROOT" && exec env HOME="$home" XDG_CONFIG_HOME="$home/.config" APPDATA="$home/.config" XDG_DATA_HOME="$home/.local/share" DRAW_DATA_DIR="$home/.local/share/DRAW" \
        XDG_CACHE_HOME="$home/.cache" LOCALAPPDATA="$home/.cache" DISPLAY=":$n" WAYLAND_DISPLAY=wayland-qa-none XDG_CURRENT_DESKTOP="$desk" \
        XDG_SESSION_TYPE=wayland DRAW_NO_SPLASH=1 \
        QB64PE_LOG_HANDLERS=file QB64PE_LOG_SCOPES=qb64 QB64PE_LOG_LEVEL=1 QB64PE_LOG_FILE_PATH="$log" \
        timeout -k 5 40 "$DRAW_BIN" </dev/null >"$home/out.txt" 2>&1 ) &
    dpid=$!
    for t in $(seq 1 300); do grep -q 'SCREEN_init: window target' "$log" 2>/dev/null && break; sleep 0.1; done
    sleep 0.5 # (SCALE_resolve comes right after)
    kill "$dpid" 2>/dev/null; pkill -P "$dpid" 2>/dev/null; wait "$dpid" 2>/dev/null
    kill "$xpid" 2>/dev/null; wait "$xpid" 2>/dev/null
    XW_LOG="$(grep -E 'SCREEN_detect|SCREEN_init|SCALE_resolve' "$log" 2>/dev/null | sed -E 's/^.*(SCREEN_detect|SCREEN_init|SCALE_resolve)/\1/')"
    [[ -n "$XW_LOG" ]] || XW_LOG="(nothing logged: $(tail -3 "$home/out.txt" | tr '\n' ' '))"
}

xw_case "KDE 192" KDE 192
grep -q 'Xft.dpi=192' <<< "$XW_LOG" && pass "KDE Wayland session: Xft.dpi 192 read (no shell)" || fail "dpi not read: $XW_LOG"
grep -qE 'Xwayland scale 2 .* -> 8x' <<< "$XW_LOG" && pass "Xwayland scale 2: chosen for 3840x2160, drawn at 8x" || fail "want 8x: $XW_LOG"
grep -q '3840x2160' <<< "$XW_LOG" && pass "... the choice made for the desktop KWin shows (3840x2160)" || fail "not 3840x2160: $XW_LOG"
grep -q 'reducing scale' <<< "$XW_LOG" && fail "8x not kept: $XW_LOG" || { grep -qE 'SCREEN_init: desktop=7680x4320 .*scale=8x' <<< "$XW_LOG" && pass "8x kept: the chrome fits (window 6912x3888)" || fail "SCREEN_init not at 8x: $XW_LOG"; }
# the toolbox family draws into the viewport (already 8x): sized for 4x, as on a real 3840x2160;
# the window-drawn ones twice that (fdIcon 3 at 4x -> 6, past the usual cap of 4)
grep -qE 'SCALE_resolve: master=8 toolbar=2 .*fdIcon=6' <<< "$XW_LOG" && pass "toolbar 2 (as at 4x), file dialog icons 6 (2 x 3)" || fail "widget scales: $(grep SCALE_resolve <<< "$XW_LOG" | head -1)"

xw_case "KDE 96" KDE 96
if grep -q 'Xwayland scale' <<< "$XW_LOG"; then fail "Xft.dpi 96 (Scaled by the system) must not scale: $XW_LOG"
elif grep -qE '7680x4320' <<< "$XW_LOG" && grep -qE '(picked|scale=|fallback to) ?4x' <<< "$XW_LOG"; then pass "Xft.dpi 96: no Xwayland scale, 4x for 7680x4320 as before"
else fail "Xft.dpi 96: $XW_LOG"; fi

xw_case "GNOME 192" GNOME 192
grep -q 'Xwayland scale\|Wayland session on KDE' <<< "$XW_LOG" && fail "not KDE, yet scaled: $XW_LOG" || pass "not KDE (GNOME): left alone"

rm -rf "$XW_DIR"
