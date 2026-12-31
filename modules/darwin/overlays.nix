{ inputs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      # e2e_capture PTY test times out inside the darwin build sandbox.
      atuin = prev.atuin.overrideAttrs (old: {
        checkFlags = (old.checkFlags or [ ]) ++ [ "--skip=filtered_commands_leave_no_captured_output" ];
      });

      # Upstream flake omits libgit2, which nixpkgs now requires (LIBGIT2_NO_VENDOR).
      lumen = inputs.lumen.packages.${prev.stdenv.hostPlatform.system}.lumen.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ final.libgit2 ];
      });
    })
  ];
}
