{
  lib,
  pkgs,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules)
    mkService
    mkSecret
    ;
  inherit (lib) mkIf mkForce;

  cfg = config.sylveon.services.pds;
  kanidm = config.sylveon.services.kanidm;
in
{

  options.sylveon.services.pds = mkService config "pds" {
    port = 3000;

    proxy = {
      websockets = true;
      extraConfig = ''
        client_max_body_size 10G;

        proxy_buffering    off;
        proxy_read_timeout 86400s;
        proxy_send_timeout 86400s;
      '';
    };
  };

  config = mkIf cfg.enable {
    age.secrets = {
      pds-env = mkSecret {
        file = "pds.env";
        generator.script =
          { pkgs, ... }:
          ''
            for var in JWT_SECRET DPOP_SECRET MASTER_KEY; do
              echo "$var=$(${pkgs.openssl}/bin/openssl rand -base64 48)"
            done
          '';
      };

      pds-oidc-env = mkSecret {
        file = "pds-oidc.env";
      
        generator = {
          dependencies = [ config.age.secrets.kanidm-oauth2-pds ];
          script =
            { lib, decrypt, deps, ... }:
            ''
              echo "SSO_OIDC_CLIENT_SECRET=$(${decrypt} ${(lib.head deps).file})"
            '';
        };
      };
    };

    sylveon.services.postgres.databases = [ "tranquil-pds" ];

    services.tranquil-pds = {
      enable = true;
      inherit (cfg) dataDir;

      environmentFiles = [
        config.age.secrets.pds-env.path
        config.age.secrets.pds-oidc-env.path
      ];

      settings.database.url = "postgresql:///tranquil-pds?host=/run/postgresql";

      settings.server = {
        inherit (cfg) host port;
        hostname = cfg.domain;

        trusted_proxy_count = 1;
        disable_account_verification_gate = true;
      };

      settings.sso.oidc = {
        enabled = true;
        client_id = "pds";
        issuer = "https://${kanidm.domain}/oauth2/openid/pds";
        display_name = "Kanidm";
      };
    };

    # generate the config here so that the test doesnt get angry at us grr
    # otherwise a secret will be asked from the OIDC login thingy
    environment.etc."tranquil-pds/config.toml".source = mkForce (
      (pkgs.formats.toml { }).generate "tranquil-pds.toml" config.services.tranquil-pds.settings
    );

    systemd.services.tranquil-pds = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];

      serviceConfig.ReadWritePaths = [ cfg.dataDir ];
    };
  };
}
