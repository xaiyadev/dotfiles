{
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf;

  inherit (config.sylveon.hardware) cloud;
in
{
  config = mkIf (cloud == "upcloud") {
    sylveon.boot = {
      efi.enable = false;
      device = "/dev/vda";
    };

    # networking information given by our uplcoud server
    # we assume every VPS is build like that
    # https://upcloud.com/docs/products/networking/public-network/
    systemd.network.networks = {
      "10-public" = {
        matchConfig.Name = "ens3";

        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = false;
        };

        linkConfig.RequiredForOnline = "routable";
      };

      "20-utility" = {
        matchConfig.Name = "ens4";

        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = false;
        };

        dhcpV4Config = {
          UseGateway = false;
          UseDNS = false;
        };

        linkConfig.RequiredForOnline = "no";
      };

      "30-public6" = {
        matchConfig.Name = "ens5";

        networkConfig = {
          IPv6AcceptRA = true;
          IPv6PrivacyExtensions = false;
        };

        ipv6AcceptRAConfig.Token = "eui64";

        linkConfig.RequiredForOnline = "no";
      };
    };
  };
}
