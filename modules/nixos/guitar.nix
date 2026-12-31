{
  config,
  lib,
  options,
  ...
}:

{
  options.local.guitar.enable = lib.mkEnableOption "the system side of the guitar setup, plus the user-side tools";

  config = lib.mkIf config.local.guitar.enable (
    lib.optionalAttrs (options ? home-manager) {
      home-manager.sharedModules = [ { local.guitar.enable = true; } ];
    }
    // {
      services = {
        pipewire.jack.enable = true;

        # WirePlumber suspends an idle device after 5s, and waking the 2i2 can lose or
        # pop the first note.
        pipewire.wireplumber.extraConfig."51-scarlett-no-suspend"."monitor.alsa.rules" = [
          {
            matches = [ { "node.name" = "~alsa_.*Focusrite_Scarlett.*"; } ];
            actions.update-props."session.suspend-timeout-seconds" = 0;
          }
        ];
      };

      # lilv's default search path has nothing on NixOS, so hosts find no plugins
      # without LV2_PATH.
      environment.sessionVariables.LV2_PATH = [
        "$HOME/.lv2"
        "/etc/profiles/per-user/$USER/lib/lv2"
        "$HOME/.nix-profile/lib/lv2"
        "/run/current-system/sw/lib/lv2"
      ];
    }
  );
}
