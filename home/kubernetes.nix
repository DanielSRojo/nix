{ pkgs, ... }:

{
  home.packages = with pkgs; [
    argocd
    k3d
    kind
    kubectl
    kubectx
    kubelogin
    kubernetes-helm
    kustomize
  ];
}
