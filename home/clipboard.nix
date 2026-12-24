{ pkgs, ... }:

{
  home.packages =
    with pkgs;
    let
      scripts = import ../scripts { inherit pkgs; };
    in
    [
      # --- Clipboard -----------------------------------------------------------
      wl-clipboard # wl-copy and wl-paste, also the watcher for cliphist
      cliphist # the history store itself
      wl-clip-persist # see the service below

      # Bound to Super+V in the COSMIC shortcuts.
      scripts.pick-clipboard
    ];

  # --- Clipboard daemons ---------------------------------------------------------
  # cosmic-session brings up graphical-session.target and puts WAYLAND_DISPLAY in
  # the systemd user environment, so these bind to it like they would under any
  # other compositor. They start at login, not at rebuild.
  systemd.user.services =
    let
      # All three follow the session: started with it, stopped with it, and
      # restarted if the compositor drops the connection.
      sessionService = description: exec: {
        Unit = {
          Description = description;
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = exec;
          Restart = "on-failure";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    in
    {
      cliphist-text = sessionService "Store text clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";
      cliphist-image = sessionService "Store image clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store";

      # Wayland hands the clipboard to the source window, not to the compositor,
      # so copying from a program and then closing it leaves an empty clipboard.
      # This takes ownership of the selection once the original owner goes away.
      # `regular` only -- on `both` it also claims the primary selection, which is
      # what middle-click paste reads, and that gets noticeable in a terminal.
      wl-clip-persist = sessionService "Keep the Wayland clipboard after the source window exits" "${pkgs.wl-clip-persist}/bin/wl-clip-persist --clipboard regular";
    };
}
