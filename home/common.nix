{ self, ... }:

{
  imports = [
    self.homeModules.agents
    self.homeModules.bat
    self.homeModules.cli
    self.homeModules.editor
    self.homeModules.fish
    self.homeModules.git-tools
    self.homeModules.packages
    self.homeModules.starship
    ./dotfiles.nix
    ./git.nix
    ./jujutsu.nix
  ];

  home = {
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.bun/bin"
    ];

    sessionVariables = {
      # -c stops groff emitting overstrikes, which col would strip.
      MANROFFOPT = "-c";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  services.syncthing.enable = true;
}
