{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bun
    jdk21
    mise
    nodejs
    uv
  ];
}
