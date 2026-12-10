{
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    ;
in
{
  config = mkIf (config.sylveon.hardware.cloud == null) {
    # firmware updater
    services.fwupd.enable = true;
    
    hardware.enableRedistributableFirmware = lib.mkDefault true;
  };
}
