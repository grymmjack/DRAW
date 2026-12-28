#!/bin/bash
# [Linux] emu-shot.sh CORE FILE OUT.png [FRAMES]: what a machine format of native/retro_*.h looks like in an emulator:
# one picture from a RetroDECK libretro core (gambatte, nestopia, fuse, bluemsx, cap32, ...), on an X server of its own
# with a config of its own, so neither the desktop nor the RetroDECK settings are touched. FILE and OUT: full paths.
R=$(mktemp -d "$HOME/.cache/draw-emu.XXXXXX"); mkdir -p "$R"/{cfg,sys,save,shots}; C=$1 F=$2 O=$3 N=${4:-300}
B=/app/retrodeck/components/retroarch
D=$((200 + RANDOM % 500)); Xvfb :$D -screen 0 1024x768x24 >/dev/null 2>&1 & X=$!; sleep 1
cat > $R/cfg/$D.cfg <<C
config_save_on_exit = "false"
video_driver = "gl"
video_context_driver = "x"
audio_driver = "null"
input_driver = "x"
menu_driver = "null"
input_joypad_driver = "null"
system_directory = "$R/sys"
savefile_directory = "$R/save"
savestate_directory = "$R/save"
screenshot_directory = "$R/shots"
core_options_path = "$R/cfg/opts.cfg"
global_core_options = "true"
video_fullscreen = "false"
video_font_enable = "false"
video_smooth = "false"
video_vsync = "false"
fastforward_ratio = "0.0"
network_cmd_enable = "false"
discord_allow = "false"
history_list_enable = "false"
config_directory = "$R/cfg"
rgui_config_directory = "$R/cfg"
C
env -u WAYLAND_DISPLAY -u XAUTHORITY DISPLAY=:$D timeout -k 3 ${T:-60} flatpak run --unset-env=WAYLAND_DISPLAY --nosocket=wayland --socket=x11 --nodevice=dri --nodevice=all --filesystem="$R" --filesystem="$(dirname "$F")" --filesystem="$(dirname "$O")" --env=LIBGL_ALWAYS_SOFTWARE=1 --command=bash net.retrodeck.retrodeck -c "export LD_LIBRARY_PATH=$B/lib:\$LD_LIBRARY_PATH; exec $B/bin/retroarch --config $R/cfg/$D.cfg -L \$(/usr/bin/find /app/retrodeck -name ${C}_libretro.so | head -1) --max-frames=$N --max-frames-ss --max-frames-ss-path=$O --verbose '$F'" </dev/null >$O.log 2>&1
echo "rc $?"; kill $X
