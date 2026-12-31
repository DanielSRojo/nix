{
  description = "Stand-in for the private reader input, so CI can evaluate the system";

  outputs = _: {
    homeManagerModules.default =
      { lib, ... }:
      {
        options.services.koreader-sync = {
          enable = lib.mkEnableOption "KOReader reading time sync";
          host = lib.mkOption { type = lib.types.str; };
        };
      };
  };
}
