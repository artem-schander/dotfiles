#!/usr/bin/env bash

# DP-1 rotated left next to HDMI-2 (primary) when exactly that desk setup is connected,
# otherwise every connected output is switched on with its preferred mode.

connected=$(xrandr --query | awk '$2 == "connected" {print $1}')

if grep -qx 'DP-1' <<<"$connected" && grep -qx 'HDMI-2' <<<"$connected"; then
    # ugly workaround, but it works
    sleep 0.01 && xrandr --output DP-1 --mode 1920x1200 --rotate left
    sleep 0.01 && xrandr --output HDMI-2 --mode 1920x1080 --pos 1200x704 --primary
else
    xrandr --auto
fi

command -v nitrogen >/dev/null && sleep 0.05 && nitrogen --restore

echo "Monitors initialized"
exit 0
