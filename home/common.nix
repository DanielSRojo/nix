{ self, ... }:

{
  imports = [
    self.homeModules.bat
    self.homeModules.fish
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
      "$HOME/.krew/bin"
      "$HOME/.npm-global/bin"
      "$HOME/.cargo/bin"
      "$HOME/code/go/bin"
    ];

    sessionVariables = {
      GOPATH = "$HOME/code/go";
      EDITOR = "nvim";
      VISUAL = "nvim";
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
