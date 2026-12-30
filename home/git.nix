_:

{
  # Identity and the per-org includeIf blocks stay in ~/.gitconfig, untracked.
  programs.git = {
    enable = true;
    package = null;

    settings.delta.navigate = true;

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
