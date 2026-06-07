#!/bin/sh
# Dual-monitor layout: eDP-1 (laptop, primary) on the left, HDMI-1 on the right.
# If HDMI-1 is not connected, fall back to eDP-1 only.

if xrandr --query | grep -q "^HDMI-1 connected"; then
    xrandr \
        --output eDP-1  --primary --mode 1920x1200 --pos 0x0    --rotate normal \
        --output HDMI-1           --mode 3840x2160 --pos 1920x0 --rotate normal --rate 60
else
    xrandr --output eDP-1 --primary --mode 1920x1200 --pos 0x0 --rotate normal \
           --output HDMI-1 --off
fi
