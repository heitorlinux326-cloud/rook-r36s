#!/bin/bash
# Rook (Roblox engine reimplementation) - PortMaster launcher for R36S
# Video on dArkOSRE/ArkOS (bare KMSDRM, no Wayland/X11): rook-player's
# SDL2 frontend renders offscreen with wgpu/GLES and presents through
# SDL2's KMSDRM driver, like other PortMaster ports.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/rook"
cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export HOME="$GAMEDIR"
export XDG_DATA_HOME="$GAMEDIR/.local/share"
export XDG_CACHE_HOME="$GAMEDIR/.cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$GAMEDIR/places"
export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"
# Mali-G31: GLES backend (libmali/Panfrost); Vulkan only as a retry.
export WGPU_BACKEND="${WGPU_BACKEND:-gl}"

# Pick a place: argument, else first user place, else the bundled example.
PLACE="$1"
if [ -z "$PLACE" ] || [ ! -f "$PLACE" ]; then
  PLACE=$(ls "$GAMEDIR"/places/*.rbxl "$GAMEDIR"/places/*.rbxlx \
             "$GAMEDIR"/places/*.rbxm "$GAMEDIR"/places/*.rbxmx 2>/dev/null \
          | grep -v example.rbxlx | head -n 1)
  [ -z "$PLACE" ] && PLACE="$GAMEDIR/places/example.rbxlx"
fi
echo "Rook: opening $PLACE"
echo "Rook: CFW=$CFW_NAME WAYLAND_DISPLAY=$WAYLAND_DISPLAY DISPLAY=$DISPLAY"

$ESUDO chmod 666 /dev/uinput 2>/dev/null
$GPTOKEYB "rook-player" -c "$GAMEDIR/rook.gptk" &

ARGS=("$PLACE" --width 640 --height 480 --quality 1 --framerate-cap 30)

run_sdl() {
  # Force the SDL2/KMSDRM frontend; SDL picks kmsdrm when there is no
  # Wayland/X11 session. Only pin the driver when truly headless, so
  # ROCKNIX/sway sessions keep working through SDL's wayland driver.
  export ROOK_SDL=1
  if [ -z "$WAYLAND_DISPLAY" ] && [ -z "$DISPLAY" ]; then
    export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-kmsdrm}"
  fi
  echo "Rook: SDL frontend (SDL_VIDEODRIVER=$SDL_VIDEODRIVER WGPU_BACKEND=$WGPU_BACKEND)"
  ./rook-player "${ARGS[@]}"
}

run_sdl
STATUS=$?
if [ $STATUS -ne 0 ] && [ "$WGPU_BACKEND" = "gl" ]; then
  echo "GLES backend failed (exit $STATUS), retrying with Vulkan..."
  export WGPU_BACKEND=vulkan
  run_sdl
  STATUS=$?
fi

# Last resort on firmware with a compositor: the original winit window.
if [ $STATUS -ne 0 ]; then
  export ROOK_SDL=0
  unset SDL_VIDEODRIVER
  export WGPU_BACKEND=gl
  if [ -n "$WAYLAND_DISPLAY" ] || [ -n "$DISPLAY" ]; then
    echo "SDL frontend failed, trying winit window..."
    ./rook-player "${ARGS[@]}"
    STATUS=$?
  elif command -v cage >/dev/null 2>&1; then
    echo "SDL frontend failed, trying cage + winit..."
    cage -- ./rook-player "${ARGS[@]}"
    STATUS=$?
  elif command -v sway >/dev/null 2>&1; then
    echo "SDL frontend failed, trying sway + winit..."
    sway -c /dev/null --exec "./rook-player \"$PLACE\" --width 640 --height 480 --quality 1 --framerate-cap 30; swaymsg exit"
    STATUS=$?
  fi
fi

$ESUDO kill -9 $(pidof gptokeyb) 2>/dev/null
printf "\033c" > /dev/tty0 2>/dev/null
echo "Rook: exited with status $STATUS"
exit $STATUS
