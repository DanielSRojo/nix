#!/usr/bin/env bash
current=$(pactl get-default-sink)
choice=$(pactl -f json list sinks |
  jq -r --arg current "$current" \
    '.[] | [(if .name == $current then "* " else "  " end) + .description, .name] | @tsv' |
  fuzzel --dmenu --with-nth=1 --accept-nth=2 --prompt="output> ") || exit 0
if [ -n "$choice" ]; then
  pactl set-default-sink "$choice"
fi
