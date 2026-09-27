#!/usr/bin/env bash
choice=$(cliphist list | fuzzel --dmenu) || exit 0
[ -n "$choice" ] || exit 0
printf '%s\n' "$choice" | cliphist decode | wl-copy
