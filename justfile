host := "bluebox"

# Apply the configuration
switch:
    sudo nixos-rebuild switch --flake .#{{host}}

# Apply on next boot only -- use when a change touches the kernel or drivers
boot:
    sudo nixos-rebuild boot --flake .#{{host}}

# Activate without making it the boot default; reverts on reboot
test:
    sudo nixos-rebuild test --flake .#{{host}}

# Evaluate and build without activating
build:
    nixos-rebuild build --flake .#{{host}}

# Run the same checks as CI, with the private input stubbed out
check:
    nix flake check -L --override-input reader path:./ci/reader-stub --no-write-lock-file

# Build, then show which packages the current system would gain, lose or bump
diff: build
    nix store diff-closures /run/current-system ./result

# Update all flake inputs (nixpkgs, home-manager)
update:
    nix flake update --refresh

# Update only nixpkgs
update-pkgs:
    nix flake update --refresh nixpkgs

# List installed generations
generations:
    nixos-rebuild list-generations

# Format the nix files
fmt:
    nix fmt

# Remove generations older than 90 days, collect garbage, refresh boot entries
gc:
    sudo nix-collect-garbage --delete-older-than 90d
    sudo nixos-rebuild boot --flake .#{{host}}
