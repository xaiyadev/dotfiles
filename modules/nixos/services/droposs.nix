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

  cfg = config.sylveon.services.droposs;
  kanidm = config.sylveon.services.kanidm;
in
{

  options.sylveon.services.droposs = mkService config "droposs" rec {
    port = 8080; 
    domain = "apricot:${toString port}";
  };

  config = mkIf cfg.enable {
    age.secrets.droposs-oidc-env = mkSecret {
      file = "droposs-oidc.env";

      generator = {
        dependencies = [ config.age.secrets.kanidm-oauth2-droposs ];
        script =
          { lib, decrypt, deps, ... }:
            ''echo "OIDC_CLIENT_SECRET=$(${decrypt} ${(lib.head deps).file})"'';
      };
    };

    sylveon.services.postgres.databases = [ "droposs" ];
    services.postgresql.identMap = "users root droposs";

    # create needed folders
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0750 root root -"
      "d ${cfg.dataDir}/data 0750 root root -"
      "d ${cfg.dataDir}/library 0750 root root -"
    ];

    # create docker image cuz there is no nix module for it just yet
    virtualisation.oci-containers.containers.droposs = {
      image = "ghcr.io/drop-oss/drop:0.4.0-rc-6";
      ports = [ "${cfg.host}:${toString cfg.port}:3000" ];

      environment = {
        EXTERNAL_URL = "http://${cfg.domain}";
        DATABASE_URL = "postgresql://droposs@localhost/droposs?host=/run/postgresql";

        OIDC_WELLKNOWN = "https://${kanidm.domain}/oauth2/openid/droposs/.well-known/openid-configuration";
        OIDC_CLIENT_ID = "droposs";
        OIDC_SCOPES = "openid,email,profile,groups_name";
        OIDC_ADMIN_GROUP = "droposs.admins";
        OIDC_PROVIDER_NAME = "Kanidm";
        DISABLE_SIMPLE_AUTH = "true";
      };

      environmentFiles = [ config.age.secrets.droposs-oidc-env.path ];

      volumes = [
        "${cfg.dataDir}/data:/data"
        "${cfg.dataDir}/library:/library"
        "/run/postgresql:/run/postgresql"
      ];
    };

    systemd.services."${config.virtualisation.oci-containers.backend}-droposs" = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
