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

  cfg = config.sylveon.services.kitchenowl;
  kanidm = config.sylveon.services.kanidm;
  user = config.users.users.kitchenowl;
in
{

  options.sylveon.services.kitchenowl = mkService config "kitchenowl" {
    port = 8060;
    domain = "kitchen.xaiya.dev";
    proxy.websockets = true;
  };

  config = mkIf cfg.enable {
    # generate kitchenowl user
    users = {
      users.kitchenowl = {
        isSystemUser = true;
        uid = 8060;
        group = "kitchenowl";
      };
      groups.kitchenowl.gid = 8060;
    };

    age.secrets = {
      kitchenowl-jwt = mkSecret {
        file = "kitchenowl-jwt";
        generator.script = "alnum";
        owner = user.name;
      };

      kanidm-oauth2-kitchenowl.group = user.group;
    };

    sylveon.services.postgres.databases = [ "kitchenowl" ];

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0755 ${user.name} ${user.group} -"
    ];

    # kitchenowl container
    virtualisation.oci-containers.containers.kitchenowl = {
      image = "docker.io/tombursch/kitchenowl:v0.9.1";
      user = "${toString user.uid}:${toString config.users.groups.kitchenowl.gid}";
      ports = [ "${cfg.host}:${toString cfg.port}:8080" ];

      environment = {
        FRONT_URL = "https://${cfg.domain}";
        JWT_SECRET_KEY_FILE = "/run/secrets/jwt-secret-key";

        OIDC_ISSUER = "https://${kanidm.domain}/oauth2/openid/kitchenowl";
        OIDC_CLIENT_ID = "kitchenowl";
        OIDC_CLIENT_SECRET_FILE = "/run/secrets/oidc-client-secret";
        DISABLE_USERNAME_PASSWORD_LOGIN = "true";

        DB_DRIVER = "postgresql+psycopg";
        DB_HOST = "/run/postgresql";
        DB_NAME = "kitchenowl";
        DB_USER = "kitchenowl";
      };

      volumes = [
        "${cfg.dataDir}:/data"
        "${config.age.secrets.kitchenowl-jwt.path}:/run/secrets/jwt-secret-key:ro"
        "${config.age.secrets.kanidm-oauth2-kitchenowl.path}:/run/secrets/oidc-client-secret:ro"
        "/run/postgresql:/run/postgresql" # adding the postgress socket into the container
      ];
    };

    systemd.services."${config.virtualisation.oci-containers.backend}-kitchenowl" = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
