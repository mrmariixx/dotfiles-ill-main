#!/bin/sh

# Launch rules apply when each new window maps, independently of startup timing.
hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })' || exit
if command -v cava >/dev/null 2>&1; then
    hyprctl dispatch 'hl.dsp.exec_cmd("alacritty --title cava -e cava", { float = true, move = "22 monitor_h-254", size = "monitor_w-44 232" })'
fi
if command -v peaclock >/dev/null 2>&1; then
    hyprctl dispatch 'hl.dsp.exec_cmd("alacritty --title peaclock -e peaclock", { float = true, move = "monitor_w*0.68 60", size = "monitor_w*0.30 monitor_h-330" })'
fi
if command -v chromium >/dev/null 2>&1; then
    hyprctl dispatch 'hl.dsp.exec_cmd("chromium --app=https://music.apple.com/fr/home", { float = true, move = "monitor_w*0.35 60", size = "monitor_w*0.31 monitor_h-330" })'
fi
exec hyprctl dispatch 'hl.dsp.exec_cmd("alacritty --title home", { float = true, move = "22 60", size = "monitor_w*0.32 monitor_h-330" })'
