#!/bin/sh
# Prefer the personal wallpaper, then Fedora's packaged default.
for wallpaper in "$HOME/Pictures/background-01.jpg" /usr/share/backgrounds/default.jxl; do
    if [ -r "$wallpaper" ]; then
        exec swaymsg "output * bg \"$wallpaper\" fill '#1d252c'"
    fi
done

exec swaymsg "output * bg '#1d252c' solid_color"
