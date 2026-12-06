{ lib, ... }:
let
  inherit (lib) mkForce;
in
{
  imports = [
    ./fileSystem.nix
  ];

  networking.hostName = "apple";

  sylveon = {
    profiles.server.enable = true;

    users = [ "xaiya" ];

    # vps boots via BIOS
    boot = {
      efi.enable = false;
      device = "/dev/vda";
    };

    services = {
      nginx.enable = true;
      kanidm.enable = true;

      # services
      #pds.enable = true;
    };
  };

  # only ipv4 is used  TODO: set as option?
  # -> disabled in the kernel, so networkmanager can't turn it back on
  boot.kernelParams = [ "ipv6.disable=1" ];
  networking.enableIPv6 = false;

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
