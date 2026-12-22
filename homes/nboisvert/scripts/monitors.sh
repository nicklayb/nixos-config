#!/bin/sh

PRIMARY_MONITOR="eDP-1"
PRIMARY_WIDTH="1920"
PRIMARY_HEIGHT="1080"
PRIMARY_SCALING_FACTOR="1"
SECONDARY_MONITOR="HDMI-A-2"
SECONDARY_WIDTH=$(xrandr | awk "/${SECONDARY_MONITOR}/ {print \$3}" | cut -d 'x' -f 1)
SECONDARY_HEIGHT=$(xrandr | awk "/${SECONDARY_MONITOR}/ {print \$3}" | cut -d 'x' -f 2)
SCALING_FACTOR="1.0"
MODE="preferred"
ORIGIN="0x0"
AUTOMATIC_POSITION="auto"

# Applies a Hyprland monitor rule at runtime through the Lua API (Hyprland >= 0.57).
# hl.monitor merges into the output's existing rule, so mirror and disabled are always reset.
# Arguments: output, position, scale, mirrored output (optional).
enable_monitor() {
  hyprctl eval "hl.monitor({ output = \"$1\", mode = \"${MODE}\", position = \"$2\", scale = \"$3\", mirror = \"${4:-}\", disabled = false })"
}

# Disables a monitor at runtime through the Lua API. Arguments: output.
disable_monitor() {
  hyprctl eval "hl.monitor({ output = \"$1\", disabled = true })"
}

# Restarts waybar so it picks up the new monitor layout.
restart_waybar() {
  pkill --exact waybar
  hyprctl dispatch 'hl.dsp.exec_cmd("waybar")'
}

if [ -n "${SECONDARY_MONITOR}" ]; then
  WOFI_OPTIONS="Reset\nMirror\nSecondary\nLeft\nRight\nTop\nBottom"
else
  echo "No option is selected!"
  exit 1
fi

ANSWER=$(echo -e "${WOFI_OPTIONS}" | wofi --dmenu -p "How do you want to project?" |
tr '[:upper:]' '[:lower:]')
[ -z "${ANSWER}" ] && {
  echo "No option is selected!"
  exit 1
}

case ${ANSWER} in
  reset)
    hyprctl reload
    restart_waybar
    ;;
  mirror)
    enable_monitor "${PRIMARY_MONITOR}" "${AUTOMATIC_POSITION}" "${PRIMARY_SCALING_FACTOR}"
    enable_monitor "${SECONDARY_MONITOR}" "${AUTOMATIC_POSITION}" "${PRIMARY_SCALING_FACTOR}" "${PRIMARY_MONITOR}"
    restart_waybar
    ;;
  secondary)
    disable_monitor "${PRIMARY_MONITOR}"
    enable_monitor "${SECONDARY_MONITOR}" "${AUTOMATIC_POSITION}" "${SCALING_FACTOR}"
    restart_waybar
    ;;
  left)
    enable_monitor "${SECONDARY_MONITOR}" "${ORIGIN}" "${SCALING_FACTOR}"
    enable_monitor "${PRIMARY_MONITOR}" "${SECONDARY_WIDTH}x0" "${PRIMARY_SCALING_FACTOR}"
    restart_waybar
    ;;
  right)
    enable_monitor "${PRIMARY_MONITOR}" "${ORIGIN}" "${PRIMARY_SCALING_FACTOR}"
    enable_monitor "${SECONDARY_MONITOR}" "${PRIMARY_WIDTH}x0" "${SCALING_FACTOR}"
    restart_waybar
    ;;
  top)
    enable_monitor "${PRIMARY_MONITOR}" "0x${SECONDARY_HEIGHT}" "${PRIMARY_SCALING_FACTOR}"
    enable_monitor "${SECONDARY_MONITOR}" "${ORIGIN}" "${SCALING_FACTOR}"
    restart_waybar
    ;;
  bottom)
    enable_monitor "${PRIMARY_MONITOR}" "${ORIGIN}" "${PRIMARY_SCALING_FACTOR}"
    enable_monitor "${SECONDARY_MONITOR}" "0x${PRIMARY_HEIGHT}" "${SCALING_FACTOR}"
    restart_waybar
    ;;
  *)
    echo "No option is selected!"
    exit 1
    ;;
esac
