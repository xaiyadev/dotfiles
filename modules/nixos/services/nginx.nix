{ 
  config, 
  lib, 
  self,
  ... 
}:
let
  inherit (lib) 
    concatMapAttrs
    mapAttrs'
    nameValuePair
    filterAttrs
    ;

  inherit (lib.options) 
    mkOption
    mkEnableOption
    ;

  inherit (lib.modules) 
    mkIf
    mkDefault
    ;

  inherit (lib.types) 
    submodule
    attrsOf
    ;

  cfg = config.sylveon.services.nginx;
in
{
  # taken from: 
  # https://github.com/getchoo/borealis/blob/6e5ad4fb14a0de172c64e0d6a9d6f63ed7df88e6/modules/nixos/mixins/nginx.nix
  options = {
    sylveon.services.nginx.enable = mkEnableOption "nginx";

    services.nginx.virtualHosts = mkOption {
      type = attrsOf (
        submodule {
          config = {
            enableACME = mkDefault true;
            forceSSL = mkDefault true;
          };
        }
      );
    };
  };

  config = mkIf cfg.enable {
    users.users.nginx.extraGroups = [ "acme" ];
    networking.firewall.allowedTCPPorts = [ 80 443 ];

    security.acme = {
      acceptTerms = true;
      defaults.email = "d.schumin@proton.me";
    };

    services.nginx = {
      enable = true;

      recommendedBrotliSettings = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      experimentalZstdSettings = true;

      # merge all our systems configuration into one
      # we filter through all our services and only use the once whom have the nginx proxy enabled
      # then we generate the locatiosn entry based on that and merge it together
      virtualHosts = concatMapAttrs (hostname: host: 
        let
          # check if the generated config is on the same machine or not
          upstream = if hostname == config.networking.hostName then "127.0.0.1" else hostname;
        in
        mapAttrs' (_: s: nameValuePair s.domain {
          locations."/" = {
            proxyPass = "http://${upstream}:${toString s.port}";
            proxyWebsockets = s.proxy.websockets;
            extraConfig = s.proxy.extraConfig;
          };
        }) (filterAttrs (_: s: s.enable && (s.proxy.enable or false)) host.config.sylveon.services) 
      ) self.nixosConfigurations;
    };

    systemd.services.nginx = {
      after = [ "tailscaled.service" ];
      wants = [ "tailscaled.service" ];
    };
  };
}
