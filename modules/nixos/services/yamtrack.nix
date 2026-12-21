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

  port = 8090;

  cfg = config.sylveon.services.yamtrack;
  kanidm = config.sylveon.services.kanidm;
  user = config.users.users.yamtrack;
  backend = config.virtualisation.oci-containers.backend;
in
{

  options.sylveon.services.yamtrack = mkService config "yamtrack" { inherit port; };

  config = mkIf cfg.enable {
    users = {
      users.yamtrack = {
        isSystemUser = true;

        uid = port;
        group = "yamtrack";
      };

      groups.yamtrack.gid = port;
    };

    age.secrets.yamtrack-env = mkSecret {
      file = "yamtrack.env";

      # create the OIDC config for kanidm
      # we generate it here because we need the secret in that json
      # Yamtrack doesnt have a env variable for this secret so we gotta create it all ourself
      generator = {
        dependencies = [ config.age.secrets.kanidm-oauth2-yamtrack ];
        script =
          { lib, pkgs, decrypt, deps, ... }:
          ''
            secret=$(${decrypt} ${(lib.head deps).file})

            json=${lib.escapeShellArg (builtins.toJSON {
              openid_connect = {
                OAUTH_PKCE_ENABLED = true;

                APPS = [
                  {
                    provider_id = "kanidm";
                    name = "Kanidm";
                    client_id = "yamtrack";
                    secret = "@secret@";
                    settings.server_url = "https://${kanidm.domain}/oauth2/openid/yamtrack";
                  }
                ];
              };
            })}

            echo "SECRET=$(${pkgs.openssl}/bin/openssl rand -hex 32)"
            echo "SOCIALACCOUNT_PROVIDERS=''${json//@secret@/$secret}"
          '';
      };
    };

    sylveon.services.postgres.databases = [ "yamtrack" ];
    services.postgresql.identMap = "users root yamtrack";

    virtualisation.oci-containers.containers = {
      yamtrack-redis = {
        image = "docker.io/library/redis:8-alpine";
        ports = [ "${cfg.host}:${toString cfg.port}:8000" ];
      };

      yamtrack = {
        image = "ghcr.io/fuzzygrim/yamtrack:0.26.3";
        dependsOn = [ "yamtrack-redis" ];
        extraOptions = [ "--network=container:yamtrack-redis" ];

        environment = {
          URLS = "https://${cfg.domain}";
          TZ = "Europe/Berlin";
          PUID = toString user.uid;
          PGID = toString config.users.groups.yamtrack.gid;

          REDIS_URL = "redis://localhost:6379";

          DB_HOST = "/run/postgresql";
          DB_PORT = "5432";
          DB_NAME = "yamtrack";
          DB_USER = "yamtrack";
          DB_PASSWORD = "";

          SOCIAL_PROVIDERS = "allauth.socialaccount.providers.openid_connect";
          SOCIALACCOUNT_ONLY = "True";
          REDIRECT_LOGIN_TO_SSO = "True";
        };

        environmentFiles = [ config.age.secrets.yamtrack-env.path ];

        volumes = [ "/run/postgresql:/run/postgresql" ];
      };
    };

    systemd.services."${backend}-yamtrack" = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
