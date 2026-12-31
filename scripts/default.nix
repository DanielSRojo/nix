# The shell scripts home.nix installs, one attribute each. The bodies live in
# the .sh files beside this one so they get syntax highlighting and shellcheck
# in the editor; writeShellApplication adds the shebang and `set -euo pipefail`
# and runs shellcheck again at build time.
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
