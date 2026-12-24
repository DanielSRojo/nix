{
  name = "low-latency-audio";

  nodes.machine = {
    imports = [ ../modules/nixos/low-latency.nix ];

    local.audio.lowLatency = {
      enable = true;
      quantum = 128;
      minQuantum = 32;
    };

    services.pipewire.enable = true;

    # PipeWire's stock config raises min-quantum to 1024 inside VMs, which would
    # hide the value under test. Later rules win, so this one puts it back.
    services.pipewire.extraConfig.pipewire."99-undo-vm-override"."context.properties.rules" = [
      {
        matches = [ { "cpu.vm.name" = "~.*"; } ];
        actions.update-props."default.clock.min-quantum" = 32;
      }
    ];

    users.users.musician = {
      isNormalUser = true;
      uid = 1000;
      extraGroups = [ "audio" ];
      linger = true;
    };
  };

  testScript = ''
    def musician(command):
        return machine.succeed(f"su - musician -c '{command}'").strip()

    machine.wait_for_unit("user@1000.service")

    with subtest("audio group may use realtime scheduling and lock memory"):
        t.assertEqual(musician("ulimit -r"), "95")
        t.assertEqual(musician("ulimit -l"), "unlimited")

    with subtest("PipeWire runs with the requested quantum"):
        env = "XDG_RUNTIME_DIR=/run/user/1000"
        musician(f"{env} systemctl --user start pipewire.service")
        machine.wait_until_succeeds(f"su - musician -c '{env} pw-metadata -n settings'")
        settings = musician(f"{env} pw-metadata -n settings")
        t.assertIn("key:'clock.quantum' value:'128'", settings)
        t.assertIn("key:'clock.min-quantum' value:'32'", settings)

    with subtest("kernel preempts fully"):
        t.assertIn("preempt=full", machine.succeed("cat /proc/cmdline"))
  '';
}
