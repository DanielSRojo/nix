{ pkgs, ... }:

{
  home.packages =
    with pkgs;
    let
      scripts = import ../scripts { inherit pkgs; };
    in
    [
      wl-clipboard # wl-copy and wl-paste, also the watcher for cliphist
      cliphist # the history store itself
      wl-clip-persist

      scripts.pick-clipboard
    ];

  # cosmic-session puts WAYLAND_DISPLAY in the systemd user environment and
  # brings up graphical-session.target, so these start at login, not at rebuild.
  systemd.user.services =
    let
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

      # Wayland drops the clipboard when the source window closes; this takes
      # ownership of it. `regular` only: `both` also claims the primary selection
      # (middle-click paste), which gets noticeable in a terminal.
      wl-clip-persist = sessionService "Keep the Wayland clipboard after the source window exits" "${pkgs.wl-clip-persist}/bin/wl-clip-persist --clipboard regular";
    };
}
