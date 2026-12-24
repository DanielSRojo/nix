{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- Gaming ---------------------------------------------------------------
    # Steam itself and the gamemode daemon are in modules/nixos/gaming.nix.
    mangohud # frame times and sensors on an overlay; needs a per-title launch option
    protontricks # winetricks that knows about Proton prefixes
    headsetcontrol # Arctis 7+ sidetone, battery and inactive time; udev rules in modules/nixos/audio.nix
  ];
}
