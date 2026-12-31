# Fast-moving AI CLIs are managed by mise

**Status:** Active since 2026-11-22

## Problem

`claude-code` and `opencode` ship several releases a week. Neither nix nor
homebrew kept up, and both had gone wrong in a different way:

- **`claude-code` was installed twice.** `hosts/max/packages.nix` pulled it from
  nixpkgs at 2.1.323, while the native installer's copy at `~/.local/bin/claude`
  (2.1.330) won on `PATH`. The nix copy never ran — it was closure weight that
  also made `claude --version` disagree with what the config said was installed.
- **`opencode` was in homebrew only because nix cannot build it.** The formula
  entry carried the note *"Not in nix: its node_modules derivation fails with a
  hash mismatch."* Homebrew offers no per-formula pinning, and
  `onActivation.upgrade` is deliberately `false` here, so the tool only moved
  when `just brew-upgrade` moved *everything*.

Both tools are leaf CLIs: nothing else in the closure depends on them, so there
is no reason for them to be tied to the system rebuild cycle.

## Solution

Manage exactly these two with mise, which was already installed via
`home/darwin-packages.nix` but completely unused — no config, no plugins, not
activated in any shell.

- Pins live in `~/.config/mise/config.toml`, linked from
  `home/config/mise/`, so they are version-controlled like the rest of the config.
- Versions are **exact, never `latest`**. The registry mappings behind these
  (`aqua:anthropics/claude-code`, `aqua:anomalyco/opencode`) are third-party, so
  a bad day upstream must not silently swap the editor out from under a running
  session. This mirrors the reasoning behind `onActivation.upgrade = false` for
  homebrew.
- Upgrades stay explicit, next to `just brew-upgrade`, rather than riding along
  with activation.

### What stays where

Only the tools whose release cadence their package manager cannot match moved.
`bun`, `uv`, `gh` and `go` are fast-moving but not breaking-change fast, and
nixpkgs tracks them closely enough — they stay in `home/darwin-packages.nix`.

## Keeping Claude Code from reinstalling itself

`~/.claude.json` must keep `"autoUpdates": false`. With auto-update on, Claude
Code reinstalls itself into `~/.local/bin` and recreates exactly the shadowing
problem this change removed.

## Why the shim directory is not on PATH

This machine has accumulated mise installs of roughly a hundred other tools
(`jq`, `kubectl`, `helm`, `go`, `gh`, `rg`, `terraform`, `uv` and more) from
project-level configs. mise shims resolve even when the tool is absent from the
global config, falling back to whatever version is installed. So putting
`~/.local/share/mise/shims` on `PATH` would silently shadow the nix-provided
copies of all of those from `home/darwin-packages.nix` — `jq` would become mise's
1.8.2, `kubectl` its v1.37.2, and so on.

`mise activate` adds the shim directory itself unless `activate_shims = false`,
which `~/.config/mise/config.toml` sets.

Only the two intended tools are exposed, by symlinking their individual shims
into `~/.local/bin`, which is already on `PATH`:

```
~/.local/bin/claude   -> ~/.local/share/mise/shims/claude
~/.local/bin/opencode -> ~/.local/share/mise/shims/opencode
```

That also covers scripts, launchd agents and GUI apps, where no interactive
fish ever runs. `mise activate fish` is sourced for interactive shells on top
of this; because the global config lists only these two tools, activation
prepends only their paths and cannot shadow anything else.

If a third tool is added to `[tools]`, add the matching symlink too.

## Runbook

```sh
just mise-outdated   # what has a newer release than the pin
just mise-upgrade    # bump and rewrite the pins
```

`mise upgrade --bump` rewrites `~/.config/mise/config.toml`, which is
`home/config/mise/config.toml` here. Commit the new pins.

Adding another tool:

```sh
mise use -g <tool>@<version>
```

Then commit the change to `home/config/mise/config.toml`.
