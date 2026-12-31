# Script bodies live in .sh files for highlighting and shellcheck;
# writeShellApplication adds the shebang and `set -euo pipefail`.
{ pkgs }:

let
  script =
    name: runtimeInputs:
    pkgs.writeShellApplication {
      inherit name runtimeInputs;
      text = builtins.readFile ./${name}.sh;
    };
in
with pkgs;
{
  pick-clipboard = script "pick-clipboard" [
    cliphist
    wl-clipboard
    fuzzel
  ];

  pick-audio-output = script "pick-audio-output" [
    pulseaudio # pactl; the daemon is never started
    jq
    fuzzel
  ];

  pick-audio-input = script "pick-audio-input" [
    pulseaudio
    jq
    fuzzel
  ];

  wait-for-tray = script "wait-for-tray" [
    coreutils
    systemd
  ];

  cosmic-greeter = script "cosmic-greeter" [ coreutils ];
}
