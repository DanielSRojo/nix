# Command line tools every host gets.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    fd
    fzf
    stow
    tealdeer
    tree
    wget
    nushell
    just
    nh
    croc
  ];

  programs = {
    btop.enable = true;

    eza = {
      enable = true;
      enableBashIntegration = false;
      enableFishIntegration = false;
      enableZshIntegration = false;
    };

    jq.enable = true;

    ripgrep.enable = true;
  };
}
