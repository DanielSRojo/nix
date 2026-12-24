{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- Shell & navigation ------------------------------------------------
    atuin
    starship
    zoxide
    nushell
    zellij
    tmux
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # --- zellij at shutdown ---------------------------------------------------------
  # zellij 0.45.1 registers a SIGTERM handler each time a pane's process exits
  # (handle_command_exit in zellij-server/src/os_input_output_unix.rs runs only
  # after child.wait() has returned) and signal-hook never restores the default
  # action. So once any pane has closed, the server ignores SIGTERM for the rest
  # of its life, and stopping Ghostty's scope at shutdown sat out the full stop
  # timeout before the SIGKILL. SIGHUP is not caught, so sending it alongside
  # SIGTERM ends the server straight away. The prefix drop-in matches every
  # transient app-ghostty-surface-transient-<pid>.scope.
  xdg.configFile."systemd/user/app-ghostty-.scope.d/sighup.conf".text = ''
    [Scope]
    SendSIGHUP=yes
  '';
}
