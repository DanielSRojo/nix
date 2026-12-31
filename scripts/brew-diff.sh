#!/usr/bin/env bash
set -eu
host=$1
# cleanup = "zap" removes anything not declared in hosts/max/homebrew.nix, so
# read the '-' lines carefully: for casks, zap also deletes app data.
# `brew leaves` (not `brew list`) matches what cleanup considers, since
# dependencies of declared packages are kept.
echo "Homebrew changes (- removed by zap, + installed):"
diff \
  <(brew list --casks --full-name | sort) \
  <(nix eval --json ".#darwinConfigurations.$host.config.homebrew.casks" | jq -r '.[].name' | sort) |
  grep '^[<>]' | sed 's/^< /- cask /;s/^> /+ cask /' || true
diff \
  <(brew leaves | sort) \
  <(nix eval --json ".#darwinConfigurations.$host.config.homebrew.brews" | jq -r '.[].name' | sort) |
  grep '^[<>]' | sed 's/^< /- brew /;s/^> /+ brew /' || true
