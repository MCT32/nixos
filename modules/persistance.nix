{
  flake.modules.nixos.preservation =
    { lib, ... }:
    {
      options.persistance.root = lib.mkOption {
        type = lib.types.str;
        default = "/persist";
        description = "Root directory used for data preservation";
      };
    };
}
