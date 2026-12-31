{ username, ... }:

{
  imports = [
    ./common.nix
    ./editor.nix
    ./darwin-packages.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/Users/${username}";

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "26.11";
  };

  services.syncthing.enable = true;
}
