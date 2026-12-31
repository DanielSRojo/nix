_:

{
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    keyMode = "vi";
    mouse = true;
    clock24 = true;
    secureSocket = false;
  };
}
