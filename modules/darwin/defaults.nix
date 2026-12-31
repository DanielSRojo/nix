let
  shortcut = enabled: parameters: {
    inherit enabled;
    value = {
      type = "standard";
      inherit parameters;
    };
  };
  on = shortcut true;
  off = shortcut false;
  disabled.enabled = false;
in
{
  system.defaults = {
    dock = {
      autohide = true;
      tilesize = 65;
      show-recents = false;
      mru-spaces = false;
      minimize-to-application = true;
      show-process-indicators = true;
      wvous-br-corner = 14;
    };

    finder = {
      FXPreferredViewStyle = "clmv";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
    };

    NSGlobalDomain = {
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      "com.apple.swipescrolldirection" = false;
    };

    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = false;
    };

    # Writing AppleSymbolicHotKeys replaces the whole dictionary, so every override has to be listed.
    CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
      "15" = disabled;
      "16" = disabled;
      "17" = disabled;
      "18" = disabled;
      "19" = disabled;
      "20" = disabled;
      "21" = disabled;
      "22" = disabled;
      "23" = disabled;
      "24" = disabled;
      "25" = disabled;
      "26" = disabled;
      "60" = off [
        32
        49
        262144
      ];
      "61" = off [
        32
        49
        786432
      ];
      "64" = off [
        32
        49
        1048576
      ];
      "79" = on [
        44
        43
        1048576
      ];
      "80" = on [
        44
        43
        1179648
      ];
      "81" = on [
        46
        47
        1048576
      ];
      "82" = on [
        46
        47
        1179648
      ];
      "118" = on [
        49
        18
        1048576
      ];
      "119" = on [
        50
        19
        1048576
      ];
      "120" = on [
        51
        20
        1048576
      ];
      "121" = on [
        52
        21
        1048576
      ];
      "164" = off [
        65535
        65535
        0
      ];
    };
  };
}
