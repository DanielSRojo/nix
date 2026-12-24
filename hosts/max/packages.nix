{ pkgs, inputs, ... }:
{
  environment.systemPackages =
    import ../../modules/shared/packages.nix pkgs
    ++ (with pkgs; [

      # Upstream flake omits libgit2, which nixpkgs now requires (LIBGIT2_NO_VENDOR).
      (inputs.lumen.packages.${pkgs.stdenv.hostPlatform.system}.lumen.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.libgit2 ];
      }))

      bun

      # Cloud & Infrastructure
      argocd
      awscli2
      databricks-cli
      opentofu
      packer
      terragrunt

      # Container & Virtualization
      colima
      devcontainer
      docker
      lima-additional-guestagents
      podman

      # Kubernetes
      k3d
      kind
      krew
      kubectl
      kubectx
      kubelogin
      kubernetes-helm
      kustomize

      # Development
      direnv
      git-filter-repo
      hunk
      jdk21
      mise
      nodejs
      prek
      rustup
      uv

      # AI Tools
      # claude-code and opencode are managed by mise, not here. They ship several
      # releases a week, which nixpkgs and the homebrew formula lag behind; mise
      # pins exact versions in ~/.config/mise/config.toml. See docs/mise.md.
      fff-mcp
      openspec
      rtk

      # CLI Utilities
      # e2e_capture PTY test times out inside the darwin build sandbox.
      (atuin.overrideAttrs (old: {
        checkFlags = (old.checkFlags or [ ]) ++ [ "--skip=filtered_commands_leave_no_captured_output" ];
      }))
      # -prefixed, not plain coreutils: systemPath puts nix ahead of /usr/bin, so
      # unprefixed GNU ls/date/cp would shadow the BSD ones macOS scripts expect.
      # Gives gtimeout, gdate, gls, ...
      coreutils-prefixed
      croc
      curl
      pandoc
      taskwarrior3
      tuicr
      unzip
      util-linux
      watch
      wireguard-tools
      yazi
      yq

      # Shell & Terminal
      tuios
      vivid

      # Nix Tools
      mkalias
      nvd

      # Editors & Apps
      flameshot
      helix
      notion-app
      syncthing
      vim

      # Fish Plugins
      fishPlugins.autopair
      fishPlugins.bass
      fishPlugins.colored-man-pages
      fishPlugins.done
      fishPlugins.fzf
      fishPlugins.plugin-git
      fishPlugins.puffer
      fishPlugins.sponge
    ]);
}
