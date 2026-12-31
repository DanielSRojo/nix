{ pkgs, ... }:

{
  home.packages = with pkgs; [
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
  ];
}
