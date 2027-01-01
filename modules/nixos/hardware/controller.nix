{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.hardware.controller;
  prof = config.sylveon.profiles;
in
{
  options.sylveon.hardware.controller.enable =
    mkEnableOption "configuration for controllers"
    // { default = prof.gaming.enable; };

  config = mkIf cfg.enable {
    hardware.steam-hardware.enable = true;
  };
}
