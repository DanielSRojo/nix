{ pkgs, ... }:

{
  home.packages = with pkgs; [
    colima
    devcontainer
    docker
    lima-additional-guestagents
    podman
  ];
}
