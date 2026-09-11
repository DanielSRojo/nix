host := "dsrojo@bluebox"

# Apply the configuration
switch:
    nix run .#home-manager -- switch --flake .#{{host}}

# Show what would change without activating
build:
    nix build .#homeConfigurations.{{host}}.activationPackage

# Update all flake inputs (nixpkgs, home-manager)
update:
    nix flake update

# Update only nixpkgs
update-pkgs:
    nix flake update nixpkgs

# List installed generations
generations:
    nix run .#home-manager -- generations

# Format the nix files
fmt:
    nix fmt

# Remove old generations and collect garbage
gc:
    nix run .#home-manager -- expire-generations '-30 days'
    nix store gc
