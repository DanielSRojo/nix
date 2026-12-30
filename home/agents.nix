{ pkgs, ... }:

let
  # Same: on the profile for `hc`, and on the app's own PATH.
  herdr-core = pkgs.callPackage ../pkgs/herdr-core.nix { };
in
{
  home.packages = with pkgs; [
    # --- Agents -------------------------------------------------------------
    claude-code
    opencode
    openspec
    (callPackage ../pkgs/omp.nix { }) # oh-my-pi
    (callPackage ../pkgs/herdr-app.nix { inherit herdr-core; })
    herdr-core # hc
  ];
}
