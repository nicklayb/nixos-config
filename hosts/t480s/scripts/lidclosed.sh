#!/bin/sh

INTERNAL_MONITOR="eDP-1"
ADAPTER_ONLINE_STATUS="Adapter 0: on-line"

# Disables the internal display through the Hyprland Lua API (Hyprland >= 0.57).
# The lid-open binding runs `hyprctl reload`, which clears this runtime rule.
if [ "$(acpi -a)" = "${ADAPTER_ONLINE_STATUS}" ]
then
  hyprctl eval "hl.monitor({ output = \"${INTERNAL_MONITOR}\", disabled = true })"
fi
