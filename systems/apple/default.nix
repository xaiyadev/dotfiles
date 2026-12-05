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

      # services
      pds.enable = true;

      # system stats for the glance dashboard
      glance.agent = {
        enable = true;
        address = "100.123.111.113";
      };
    };
  };

  # immich itself always hands out share.xaiya.dev/share/<key>, those links are sent on to /photos/<key>
  services.nginx.virtualHosts."share.xaiya.dev".locations."/share/".extraConfig = ''
    rewrite ^/share/(.*)$ /photos/$1 redirect;
  '';

  # this is a public vps, we dont want others to ssh into it ( TODO: make this a public option? no ssh in general for public address?)
  services.openssh.openFirewall = mkForce false;

  # only ipv4 is used  TODO: set as option?
  # -> disabled in the kernel, so networkmanager can't turn it back on
  boot.kernelParams = [ "ipv6.disable=1" ];
  networking.enableIPv6 = false;

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
