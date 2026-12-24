{ pkgs, ... }:

let
  # Same: on the profile for `hc`, and on the app's own PATH.
  herdr-core = pkgs.callPackage ../pkgs/herdr-core.nix { };
in
{
  home.packages = with pkgs; [
    # --- Agents -------------------------------------------------------------
    claude-code
    # nixpkgs' opencode 2.2.5 ships a stale node_modules FOD hash; drop the
    # override once nixpkgs fixes it.
    (opencode.overrideAttrs (old: {
      node_modules = old.node_modules.overrideAttrs {
        outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
      };
    }))
    openspec
    (callPackage ../pkgs/omp.nix { }) # oh-my-pi
    (callPackage ../pkgs/herdr-app.nix { inherit herdr-core; })
    herdr-core # hc
  ];
}
