#!/bin/bash

# PortMaster preamble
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

# Adjust these to your paths and desired godot version
GAMEDIR=/$directory/ports/desksaw
godot_runtime="godot_4.7.1"
godot_executable="godot471.$DEVICE_ARCH"
pck_filename="deskSaw040LINUX.pck"
gptk_filename="desksaw.gptk"

# Logging
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Create directory for save files
CONFDIR="$GAMEDIR/conf/"
$ESUDO mkdir -p "${CONFDIR}"

# Mount Weston runtime
weston_dir=/tmp/weston
$ESUDO mkdir -p "${weston_dir}"
weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
    $ESUDO umount "${weston_dir}"
fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"

# Mount Godot runtime
godot_dir=/tmp/godot
$ESUDO mkdir -p "${godot_dir}"
if [ ! -f "$controlfolder/libs/${godot_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${godot_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
    $ESUDO umount "${godot_dir}"
fi
$ESUDO mount "$controlfolder/libs/${godot_runtime}.squashfs" "${godot_dir}"


cd "$GAMEDIR"

# Extract game data
ARCHIVE_FILE="gamedata.tar.gz"

if [[ -f "$ARCHIVE_FILE" ]]; then
    pm_message "Extracting game data, this can take a few minutes..." --title "Please wait"
    if ! gunzip -c "$ARCHIVE_FILE" | tar --no-same-owner -xf -; then
        pm_message "Could not extract $ARCHIVE_FILE. Check that there is enough free space, then launch again."
        sleep 5
        exit 1
    fi
    $ESUDO rm -f "$ARCHIVE_FILE"
elif [[ ! -f "$GAMEDIR/data_StartingOver_linuxbsd_arm64/GodotSharp.dll" ]]; then
    pm_message "No game data found and $ARCHIVE_FILE is missing. Reinstall the port."
    sleep 5
    exit 1
fi

# Extract conf and skin data
CONF_SKIN_FILE="conf.skins.tar.gz"

if [[ -f "$CONF_SKIN_FILE" ]]; then
    pm_message "Extracting config and skin data, this can take a few minutes..." --title "Please wait"
    if ! gunzip -c "$CONF_SKIN_FILE" | tar --no-same-owner -xf -; then
        pm_message "Could not extract $CONF_SKIN_FILE. Check that there is enough free space, then launch again."
        sleep 5
        exit 1
    fi
    $ESUDO rm -f "$CONF_SKIN_FILE"
elif [[ ! -f "$GAMEDIR/conf/deedee14/desksawPRE-RELEASE/CONFIG.json" ]]; then
    pm_message "No game data found and $CONF_SKIN_FILE is missing. Reinstall the port."
    sleep 5
    exit 1
fi

pm_platform_helper "$GAMEDIR/$BINARY"

$GPTOKEYB "deskSaw040LINUX" -c "$GAMEDIR/$gptk_filename" &

$ESUDO env CRUSTY_SHOW_CURSOR=1 $weston_dir/westonwrap.sh headless noop kiosk crusty_x11egl \
XDG_DATA_HOME=$CONFDIR \
$GAMEDIR/deskSaw040LINUX \
--resolution 640x480 \
--rendering-driver opengl3_es --audio-driver ALSA

#Clean up after ourselves
$ESUDO $weston_dir/westonwrap.sh cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
    $ESUDO umount "${weston_dir}"
    $ESUDO umount "${godot_dir}"
fi
pm_finish