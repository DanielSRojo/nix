_:

{
  # Identity and the per-org includeIf blocks stay in ~/.gitconfig, untracked.
  programs.delta = {
    enableGitIntegration = true;
    options.navigate = true;
  };

  programs.git = {
    enable = true;
    package = null;

    ignores = [
      ".claude/"
      "CLAUDE.md"
      "openspec/"
      ".tinglemap.md"
      ".codegraph/"
      ".superpowers"
      "docs/superpowers/"
      ".rtk/"
    ];
  };
}
