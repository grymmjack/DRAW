#!/bin/bash
# DEV/offdraw.sh CMD ARGS... : run a DRAW build (or any QB64 program) offscreen - its own
# Xvfb and a throwaway HOME / XDG profile - never on the desktop. [Linux]
#   DEV/offdraw.sh ./DRAW.run art.png --export /tmp/art.bsv
# A bare ./DRAW.run from a terminal takes that terminal's DISPLAY: even --export opens a
# window on it. OFFDRAW_TIMEOUT = seconds before it is stopped (100).
# [Linux] never heard (OFFDRAW_SOUND=1: with sound)
[ "${OFFDRAW_SOUND:-0}" = 1 ] || export PULSE_SERVER=unix:/nonexistent PIPEWIRE_REMOTE=/nonexistent ALSA_CONFIG_PATH=/dev/null JACK_NO_START_SERVER=1
H=$(mktemp -d /tmp/offdraw-XXXXXX) || exit 1
trap 'rm -rf "$H"' EXIT
mkdir -p "$H/home"
env -u WAYLAND_DISPLAY -u DISPLAY -u DBUS_SESSION_BUS_ADDRESS -u XDG_SESSION_TYPE \
    HOME="$H/home" XDG_CONFIG_HOME="$H/home/.config" XDG_DATA_HOME="$H/home/.local/share" XDG_CACHE_HOME="$H/home/.cache" \
    MESA_SHADER_CACHE_DISABLE=true __GL_SHADER_DISK_CACHE=0 \
    xvfb-run -a -s "-screen 0 1920x1080x24" timeout -k 5 "${OFFDRAW_TIMEOUT:-100}" "$@" </dev/null
