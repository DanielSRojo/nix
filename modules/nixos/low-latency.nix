{ config, lib, ... }:

let
  cfg = config.local.audio.lowLatency;
in
{
  options.local.audio.lowLatency = {
    enable = lib.mkEnableOption "low latency audio with PipeWire";

    quantum = lib.mkOption {
      type = lib.types.ints.positive;
      default = 256;
      description = "Default PipeWire buffer size in frames. 256 is about 5ms at 48kHz.";
    };

    minQuantum = lib.mkOption {
      type = lib.types.ints.positive;
      default = 64;
      description = "Smallest buffer a client may negotiate, in frames.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "audio";
      description = "Group allowed to use realtime scheduling and lock memory.";
    };

    rtPriority = lib.mkOption {
      type = lib.types.ints.between 1 99;
      default = 95;
      description = "Highest realtime priority the group may request.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.minQuantum <= cfg.quantum;
        message = "local.audio.lowLatency.minQuantum must not be larger than quantum";
      }
    ];

    services.pipewire.extraConfig.pipewire."92-low-latency"."context.properties" = {
      "default.clock.quantum" = cfg.quantum;
      "default.clock.min-quantum" = cfg.minQuantum;
    };

    # Real rlimits let PipeWire take RT directly instead of asking rtkit for it.
    # Applies at login, not at rebuild.
    security.rtkit.enable = true;
    security.pam.loginLimits = [
      {
        domain = "@${cfg.group}";
        item = "rtprio";
        type = "-";
        value = toString cfg.rtPriority;
      }
      {
        domain = "@${cfg.group}";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }
    ];

    # COSMIC enables this. It periodically resets matching processes to SCHED_OTHER,
    # which knocks PipeWire clients and rtkit-promoted audio threads out of RT.
    services.system76-scheduler.enable = false;

    # Lazy preemption (the default) makes a waking audio thread wait for the next
    # tick. system76-scheduler used to switch this on AC.
    boot.kernelParams = [ "preempt=full" ];
  };
}
