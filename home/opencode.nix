{
  programs.opencode = {
    enable = true;
    package = null;

    context = ./config/opencode/AGENTS.md;

    settings = {
      plugins = [ "opencode-claude-auth@latest" ];
      mcp.servers.codegraph = {
        type = "local";
        command = [
          "codegraph"
          "serve"
          "--mcp"
        ];
      };
    };

    cli = {
      theme = {
        name = "github";
        mode = "system";
      };
      plugins = [
        {
          package = "@leohenon/opencode-vim-plugin@beta";
          options = {
            enabled = true;
            vim_enter_submit = true;
            vim_insert_after_submit = true;
          };
        }
      ];
      keybinds."input.newline" = "shift+return,ctrl+j";
      diffs.wrap = "word";
      session = {
        sidebar = "hide";
        scrollbar = false;
        thinking = "show";
      };
      animations = true;
      tabs.mode = "off";
      prompt.editor = true;
    };
  };
}
