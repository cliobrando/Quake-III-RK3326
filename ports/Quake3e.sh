#!/bin/bash
# Quake III Arena (Quake3e, Vulkan) for RK3326 handhelds: https://github.com/cliobrando/Quake-III-RK3326
DIR="$(dirname "$(readlink -f "$0")")/quake3e"
controlfolder="/opt/system/Tools/PortMaster"
[ -d "$controlfolder" ] || controlfolder="/roms/ports/PortMaster"
source "$controlfolder/control.txt"
get_controls

> "$DIR/log.txt" && exec > >(tee "$DIR/log.txt") 2>&1
cd "$DIR" || exit 1

# The size of the screen; menus and status bar grow with it
W=${DISPLAY_WIDTH:-640} H=${DISPLAY_HEIGHT:-480}
SCALE=$(awk -v w="$W" -v h="$H" 'BEGIN { s = (w < h ? w : h) / 424; printf "%.2f", s < 1 ? 1 : s }')

# The system's own SDL2, wherever it is
for S in /usr/lib/kisos/libSDL2-2.0.so.0 /usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0; do
  [ -e "$S" ] && export LD_PRELOAD=$S && break
done
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if [ ! -e baseq3/pak0.pk3 ]; then echo "No game data: copy your pak0.pk3 to pak8.pk3 into $DIR/baseq3/"; exit 1; fi

# The game's own setup knows no gamepad: done once, change it later under Setup > Controls.
# The sticks' turning speed follows "Mouse Speed" there.
C="$HOME/.q3a/baseq3/q3config.cfg"; mkdir -p "$(dirname "$C")"
grep -q 'PAD0_' "$C" 2>/dev/null || cat >> "$C" <<'B'
bind PAD0_LEFTSTICK_UP "+forward"
bind PAD0_LEFTSTICK_DOWN "+back"
bind PAD0_LEFTSTICK_LEFT "+moveleft"
bind PAD0_LEFTSTICK_RIGHT "+moveright"
bind PAD0_RIGHTSTICK_UP "+lookup"
bind PAD0_RIGHTSTICK_DOWN "+lookdown"
bind PAD0_RIGHTSTICK_LEFT "+left"
bind PAD0_RIGHTSTICK_RIGHT "+right"
bind PAD0_RIGHTTRIGGER "+attack"
bind PAD0_LEFTTRIGGER "+moveup"
bind PAD0_RIGHTSHOULDER "weapnext"
bind PAD0_LEFTSHOULDER "weapprev"
bind PAD0_A "+moveup"
bind PAD0_B "+movedown"
bind PAD0_X "+button2"
bind PAD0_Y "+zoom"
bind PAD0_DPAD_UP "+button3"
bind PAD0_DPAD_DOWN "+movedown"
bind PAD0_DPAD_LEFT "weapprev"
bind PAD0_DPAD_RIGHT "weapnext"
bind PAD0_BACK "+scores"
bind PAD0_LEFTSTICK_CLICK "+speed"
bind PAD0_RIGHTSTICK_CLICK "+zoom"
seta j_yaw "-0.0055"
seta j_pitch "0.0035"
seta j_forward "-0.0039"
seta j_side "0.0039"
B

chmod +x ./quake3e.aarch64 2>/dev/null
./quake3e.aarch64 +set cl_renderer vulkan +set r_mode -1 +set r_customwidth "$W" +set r_customheight "$H" +set r_customaspect 1 \
  +set cg_fov 90 +set com_maxfps 60 +set in_joystick 1 +set in_joystickUseAnalog 1 +set con_scale "$SCALE" +set s_khz 44 "$@"
