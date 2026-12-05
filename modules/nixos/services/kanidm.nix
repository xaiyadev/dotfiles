{
  lib,
  pkgs,
  self,
  config,
  ...
}:
let
  inherit (lib) mkIf;
  inherit (self.lib.modules) mkService;

  cfg = config.sylveon.services.kanidm;
  certDir = config.security.acme.certs.${cfg.domain}.directory;
in
{
  options.sylveon.services.kanidm = mkService "sso" { port = 8443; };

  config = mkIf cfg.enable {
    services.kanidm = {
      # has to be an explicit version, upgrades are one version at a time
      package = pkgs.kanidm_1_12;

      server = {
        enable = true;

        settings = {
          version = "2";
          inherit (cfg) domain;
          origin = "https://${cfg.domain}";
          bindaddress = "${cfg.host}:${toString cfg.port}";
          tls_chain = "${certDir}/fullchain.pem";
          tls_key = "${certDir}/key.pem";
        };
      };
    };

    # the cert belongs to the group of nginx
    users.users.kanidm.extraGroups = [ config.services.nginx.group ];
    security.acme.certs.${cfg.domain}.reloadServices = [ "kanidm.service" ];

    services.nginx.virtualHosts.${cfg.domain}.locations."/" = {
      proxyPass = "https://${cfg.host}:${toString cfg.port}";

      extraConfig = ''
        proxy_ssl_server_name on;
        proxy_ssl_name ${cfg.domain};
      '';
    };
  };
}

