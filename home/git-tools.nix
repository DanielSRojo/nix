_:

{
  programs = {
    delta.enable = true;

    gh = {
      enable = true;
      gitCredentialHelper.enable = false;
      settings.aliases.co = "pr checkout";
    };
  };
}
