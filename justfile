host := if os() == "macos" { "max" } else { "bluebox" }

# List available recipes
default:
    @just --list

# Apply the configuration
[linux]
switch:
    sudo nixos-rebuild switch --flake .#{{host}}

# Apply on next boot only -- use when a change touches the kernel or drivers
[linux]
boot:
    sudo nixos-rebuild boot --flake .#{{host}}

# Activate without making it the boot default; reverts on reboot
[linux]
test:
    sudo nixos-rebuild test --flake .#{{host}}

# Evaluate and build without activating
[linux]
build:
    nixos-rebuild build --flake .#{{host}}

# Build, then show which packages the current system would gain, lose or bump
[linux]
diff: build
    nix store diff-closures /run/current-system ./result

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
    nixos-rebuild list-generations

# Activate the configuration (prompts first - zap removes undeclared packages)
[macos]
switch:
    #!/usr/bin/env bash
    set -eu
    read -r -p "Apply the new configuration? [y/N] " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
    sudo darwin-rebuild switch --flake .#{{ host }}
    rm -f result

# Build the configuration without activating it
[macos]
build:
    #!/usr/bin/env bash
    set -eu
    darwin-rebuild build --flake .#{{ host }} \
      2> >(grep -v "warning: Git tree.*has uncommitted changes" >&2)
    # darwin-rebuild build always drops a `result` GC root in the checkout; the
    # store path stays until `just gc`, so nothing here needs the symlink.
    rm -f result

# Show everything activating would change (nix closure + homebrew)
[macos]
diff: nix-diff brew-diff

# Compare the nix closure against the running system
[macos]
nix-diff:
    #!/usr/bin/env bash
    set -eu
    nix store diff-closures /run/current-system .#darwinConfigurations.{{ host }}.system \
      2> >(grep -v "warning: Git tree.*has uncommitted changes" >&2)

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

# Show which mise-managed tools have a newer release than the pinned version
[macos]
mise-outdated:
    mise outdated

# Bump the mise-managed tools and rewrite the pins in ~/.config/mise/config.toml
# (commit the result: it is home/config/mise/config.toml)
[macos]
mise-upgrade:
    mise upgrade --bump

# Bump the flake inputs this host uses
[macos]
update-inputs:
    nix flake update nixpkgs-darwin nix-darwin home-manager-darwin nix-homebrew homebrew-lzhgus lumen

# Update inputs, upgrade brew and mise tools, preview the result, then activate
[macos]
update: update-inputs brew-upgrade mise-upgrade build diff switch

# Format the nix files
fmt:
    nix fmt

# Run the same checks as CI, with the private input stubbed out
check:
    nix flake check -L --override-input reader path:./ci/reader-stub --no-write-lock-file

# Remove generations older than 90 days, collect garbage, refresh boot entries
[linux]
gc:
    sudo nix-collect-garbage --delete-older-than 90d
    sudo nixos-rebuild boot --flake .#{{host}}

# Collect garbage in the nix store
[macos]
gc:
    nix store gc
