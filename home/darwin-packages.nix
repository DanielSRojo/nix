{ llm-agents }:
{ pkgs, ... }:

let
  inherit (llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) claude-code opencode;
in
{
  home.packages = with pkgs; [
    lumen

    bun

    # Cloud & Infrastructure
    argocd
    awscli2
    (azure-cli.withExtensions (
      with azure-cli-extensions;
      [
        bastion
        costmanagement
        databricks
        log-analytics
        resource-graph
        ssh
      ]
    ))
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
    git-filter-repo
    hunk
    jdk21
    mise
    nodejs
    prek
    uv

    # AI Tools
    claude-code
    opencode
    fff-mcp
    rtk

    # CLI Utilities
    # -prefixed, not plain coreutils: the nix profile comes before /usr/bin, so
    # unprefixed GNU ls/date/cp would shadow the BSD ones macOS scripts expect.
    # Gives gtimeout, gdate, gls, ...
    coreutils-prefixed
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
    nvd

    # Editors
    helix
    vim
  ];
}
