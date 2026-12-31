{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- Shell & navigation ------------------------------------------------
    tmux
  ];

}
