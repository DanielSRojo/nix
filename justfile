host := if os() == "macos" { "max" } else { "bluebox" }

# List available recipes
default:
    @just --list

# Apply the configuration
[linux]
switch:
    nh os switch . -H {{ host }}

# Apply on next boot only -- use when a change touches the kernel or drivers
[linux]
boot:
    nh os boot . -H {{ host }}

# Activate without making it the boot default; reverts on reboot
[linux]
test:
    nh os test . -H {{ host }}

# Build without activating, and show package changes vs. the running system
[linux]
build:
    nh os build . -H {{ host }}

# Same as build
[linux]
diff: build

# Update all flake inputs (nixpkgs, home-manager)
[linux]
update:
    nix flake update --refresh

# Update only nixpkgs
[linux]
update-pkgs:
    nix flake update --refresh nixpkgs

# List installed generations
[linux]
generations:
    nh os info

# Show the package diff, then activate (prompts first - zap removes undeclared packages)
[macos]
switch:
    nh darwin switch . -H {{ host }} --ask

# Build without activating, and show package changes vs. the running system
[macos]
build:
    nh darwin build . -H {{ host }}

# Show everything activating would change (nix closure + homebrew)
[macos]
diff: build brew-diff

# Preview what homebrew would add or remove on the next activation
[macos]
brew-diff:
    #!/usr/bin/env bash
    set -eu
    # cleanup = "zap" removes anything not declared in hosts/max/homebrew.nix, so
    # read the '-' lines carefully: for casks, zap also deletes app data.
    # `brew leaves` (not `brew list`) matches what cleanup considers, since
    # dependencies of declared packages are kept.
    echo "Homebrew changes (- removed by zap, + installed):"
    diff \
      <(brew list --casks --full-name | sort) \
      <(nix eval --json ".#darwinConfigurations.{{ host }}.config.homebrew.casks" | jq -r '.[].name' | sort) |
      grep '^[<>]' | sed 's/^< /- cask /;s/^> /+ cask /' || true
    diff \
      <(brew leaves | sort) \
      <(nix eval --json ".#darwinConfigurations.{{ host }}.config.homebrew.brews" | jq -r '.[].name' | sort) |
      grep '^[<>]' | sed 's/^< /- brew /;s/^> /+ brew /' || true

# Upgrade the declared homebrew packages (activation no longer does this)
[macos]
brew-upgrade:
    brew update
    brew upgrade

# Bump the flake inputs this host uses
[macos]
update-inputs:
    nix flake update llm-agents nixpkgs-darwin nix-darwin home-manager-darwin nix-homebrew homebrew-lzhgus

# Update inputs, upgrade brew, preview the result, then activate
[macos]
update: update-inputs brew-upgrade brew-diff switch

# Format the nix files
fmt:
    nix fmt

# Run the same checks as CI, with the private input stubbed out
check:
    nix flake check -L --override-input reader path:./ci/reader-stub --no-write-lock-file

# Remove generations older than 90 days, collect garbage, refresh boot entries
[linux]
gc:
    nh clean all --keep-since 90d --keep-one
    nh os boot . -H {{ host }}

# Remove generations older than 90 days, collect garbage
[macos]
gc:
    nh clean all --keep-since 90d --keep-one
