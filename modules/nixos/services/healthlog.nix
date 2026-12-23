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

  cfg = config.sylveon.services.healthlog;
  kanidm = config.sylveon.services.kanidm;
  user = config.users.users.healthlog;
  backend = config.virtualisation.oci-containers.backend;

  containerUser = "${toString user.uid}:${toString config.users.groups.healthlog.gid}";
in
{

  options.sylveon.services.healthlog = mkService config "healthlog" {
    port = 8100;
    domain = "health.xaiya.dev";

    proxy.extraConfig = ''
      client_max_body_size 1600m;
      proxy_read_timeout 300s;
      proxy_buffering off;
    '';
  };

  config = mkIf cfg.enable {
    users = {
      users.healthlog = {
        isSystemUser = true;

        uid = cfg.port;
        group = "healthlog";
      };

      groups.healthlog.gid = cfg.port;
    };

    age.secrets = {
      healthlog-env = mkSecret {
        file = "healthlog.env";

        generator = {
          dependencies = [ config.age.secrets.kanidm-oauth2-healthlog ];

          script =
            { pkgs, decrypt, lib, deps, ... }:
            ''
              echo "ENCRYPTION_KEY=$(${pkgs.openssl}/bin/openssl rand -hex 32)"
              echo "API_TOKEN_HMAC_KEY=$(${pkgs.openssl}/bin/openssl rand -hex 32)"
              echo "OIDC_CLIENT_SECRET=$(${decrypt} ${(lib.head deps).file})";
            '';
          };
      };
    };

    sylveon.services.postgres.databases = [ "healthlog" ];

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0700 ${user.name} ${user.group} -"
    ];

    virtualisation.oci-containers.containers = {
      # This is useful when you need to expose the unix:// socket through tcp.
      # heathlog checks a tcp connection to see if the database is online
      # so we create this "bridgy" thing to make sure it sees it
      # 
      # if we have multiple services doing this, maybe move it into an own service?
      healthlog-db-bridge = {
        image = "docker.io/alpine/socat:1.8.1.3";
        user = containerUser;
        ports = [ "${cfg.host}:${toString cfg.port}:3000" ];

        cmd = [
          "TCP-LISTEN:5432,bind=127.0.0.1,fork,reuseaddr"
          "UNIX-CONNECT:/run/postgresql/.s.PGSQL.5432"
        ];

        volumes = [ "/run/postgresql:/run/postgresql" ];
      };

      healthlog = {
        image = "ghcr.io/mbombeck/healthlog:v1.50.2";
        user = containerUser;
        dependsOn = [ "healthlog-db-bridge" ];
        extraOptions = [
          "--network=container:healthlog-db-bridge"
          "--tmpfs=/app/.next/cache"
        ];

        environment = {
          HOME = "/tmp";

          APP_URL = "https://${cfg.domain}";
          NEXT_PUBLIC_APP_URL = "https://${cfg.domain}";

          DATABASE_URL = "postgresql://healthlog@127.0.0.1:5432/healthlog";
          DB_APP_ROLE = "off";

          OIDC_ISSUER_URL = "https://${kanidm.domain}/oauth2/openid/healthlog";
          OIDC_CLIENT_ID = "healthlog";
          OIDC_BUTTON_LABEL = "Kanidm";
          OIDC_ONLY = "true";
        };

        environmentFiles = [ config.age.secrets.healthlog-env.path ];

        volumes = [ "${cfg.dataDir}:/var/lib/healthlog/backups" ];
      };
    };

    systemd.services."${backend}-healthlog-db-bridge" = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
