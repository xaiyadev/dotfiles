{ lib, config, ... }:
let
  inherit (lib) mkDefault mkEnableOption mkIf mkOption;
  inherit (lib.lists) optional;
  inherit (lib.types) bool listOf str;

  inherit (config.services) tailscale;

  cfg = config.sylveon.networking.tailscale;
in
{

  options.sylveon.networking.tailscale = {
    enable = mkEnableOption "Tailscale VPN" // {
      default = true;
    };

    isServer = mkOption {
      type = bool;
      default = false;
      description = ''
        Whether this tailscale device acts as the VPN server
      '';
    };

    defaultFlags = mkOption {
      type = (listOf str);
      default = [ ];
      description = ''
        Which flags should be used
      '';
    };
  };


  config = mkIf cfg.enable {
    networking.firewall = {
      # always allow trafic through the tailnet
      trustedInterfaces = [ "${tailscale.interfaceName}" ];
      
      # allow the tailscale UDP port through the firewall
      allowedUDPPorts = [ tailscale.port ];
    };

    services.tailscale = {
      enable = true;
      permitCertUid = "root";
      useRoutingFeatures = mkDefault (if cfg.isServer then "server" else "client");

      extraSetFlags =
        cfg.defaultFlags
          ++ [ "--ssh" "--accept-dns=true" ]
          ++ optional cfg.isServer "--advertise-exit-node";

    };
            
    # use nftables directly rather than letting tailscaled guess
    # <https://wiki.nixos.org/wiki/Tailscale#Native_nftables_Support_(Modern_Setup)>
    systemd.services.tailscaled.environment = mkIf config.networking.nftables.enable {
      TS_DEBUG_FIREWALL_MODE = "nftables";
    };

    # so switches reapply changed flags
    systemd.services.tailscaled-set = mkIf (tailscale.extraSetFlags != [ ]) {
      serviceConfig.RemainAfterExit = true;
    };
  };
}
