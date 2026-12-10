{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf;

  prof = config.sylveon.profiles;
in
{
  sylveon.packages = mkIf prof.graphical.enable {
    inherit (pkgs) networkmanagerapplet; # GUI tool for networking
  };

  networking.networkmanager = mkIf (config.sylveon.hardware.cloud == null) {
    enable = true;
    dns = "systemd-resolved";

    wifi = mkIf prof.laptop.enable {
      backend = "iwd";
      powersave = true;

      scanRandMacAddress = true;
    };
  };
}
