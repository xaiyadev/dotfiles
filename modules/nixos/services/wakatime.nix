{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules)
    mkService
    mkSecret
    ;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.wakatime;
  kanidm = config.sylveon.services.kanidm;
in
{

  options.sylveon.services.wakatime = mkService config "wakatime" { port = 3040; };

  config = mkIf cfg.enable {
    age.secrets = {
      wakatime-env = mkSecret {
        file = "wakatime.env";
        generator.script =
          { pkgs, ... }:
          ''
            echo "WAKAPI_PASSWORD_SALT=$(${pkgs.openssl}/bin/openssl rand -hex 32)"
          '';
      };

      wakatime-oidc-env = mkSecret {
        file = "wakatime-oidc.env";

        generator = {
          dependencies = [ config.age.secrets.kanidm-oauth2-wakatime ];
          script =
            { lib, decrypt, deps, ... }:
            ''
              echo "WAKAPI_OIDC_PROVIDERS_0_CLIENT_SECRET=$(${decrypt} ${(lib.head deps).file})"
            '';
        };
      };
    };

    sylveon.services.postgres.databases = [ "wakapi" ];

    services.wakapi = {
      enable = true;

      environmentFiles = [
        config.age.secrets.wakatime-env.path
        config.age.secrets.wakatime-oidc-env.path
      ];

      settings = {
        server = {
          listen_ipv4 = cfg.host;
          listen_ipv6 = "-";
          inherit (cfg) port;
          public_url = "https://${cfg.domain}";
        };

        mail.skip_verify_mx_record = true;

        db = {
          dialect = "postgres";
          host = "/run/postgresql";
          port = 5432;
          user = "wakapi";
          name = "wakapi";
        };

        security = {
          insecure_cookies = false;
          allow_signup = false;
          disable_local_auth = true;

          oidc = [
            {
              name = "kanidm";
              display_name = "Kanidm";
              client_id = "wakatime";
              endpoint = "https://${kanidm.domain}/oauth2/openid/wakatime";
            }
          ];
        };
      };
    };
  };
}
