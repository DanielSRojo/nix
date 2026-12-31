#!/usr/bin/env bash
for _ in $(seq 60); do
  busctl --user status org.kde.StatusNotifierWatcher >/dev/null 2>&1 && exit 0
  sleep 0.5
done
echo "no StatusNotifierWatcher after 30s; starting anyway"
