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
in
{

  options.sylveon.services.kitchenowl = mkService config "kitchenowl" {
    port = 8060;
    proxy.websockets = true;
  };

  config = mkIf cfg.enable {
    age.secrets = {
      kitchenowl-jwt = mkSecret {
        file = "kitchenowl-jwt";
        generator.script = "alnum";
      };
    };

    # kitchenowl runs on an own docker container; meaning service + name does not match
    # we gotta change it to identMap because of this
    sylveon.services.postgres.databases = [ "kitchenowl" ];
    services.postgresql.identMap = "users root kitchenowl";

    # kitchenowl container
    virtualisation.oci-containers.containers.kitchenowl = {
      image = "docker.io/tombursch/kitchenowl:latest";
      ports = [ "${cfg.host}:${toString cfg.port}:8080" ];

      environment = {
        FRONT_URL = "https://${cfg.domain}";
        JWT_SECRET_KEY_FILE = "/run/secrets/jwt-secret-key";

        OIDC_ISSUER = "https://${kanidm.domain}/oauth2/openid/kitchenowl";
        OIDC_CLIENT_ID = "kitchenowl";
        OIDC_CLIENT_SECRET_FILE = "/run/secrets/oidc-client-secret";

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
