#!/usr/bin/env bash
current=$(pactl get-default-source)
# Every sink also has a .monitor source, which is a loopback of what is
# playing, not an input. Only the real captures belong in the list.
choice=$(pactl -f json list sources |
  jq -r --arg current "$current" \
    '.[] | select(.name | endswith(".monitor") | not)
         | [(if .name == $current then "* " else "  " end) + .description, .name] | @tsv' |
  fuzzel --dmenu --with-nth=1 --accept-nth=2 --prompt="input> ") || exit 0
if [ -n "$choice" ]; then
  pactl set-default-source "$choice"
fi
