{ self, ... }:

{
  nixpkgs.config.allowUnfree = true;

  system.configurationRevision = self.rev or self.dirtyRev or null;

  # `just switch` runs darwin-rebuild under sudo; authenticate with Touch ID
  # rather than typing the password on every activation.
  security.pam.services.sudo_local.touchIdAuth = true;
}
