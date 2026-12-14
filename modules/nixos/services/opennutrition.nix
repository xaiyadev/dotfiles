{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.opennutrition;
  user = config.users.users.opennutrition;
in
{

  options.sylveon.services.opennutrition = mkService config "opennutrition" {
    port = 8070;
    domain = "nutrition.xaiya.dev";
    proxy.extraConfig = "client_max_body_size 10m;";
  };

  config = mkIf cfg.enable {
    users = {
      users.opennutrition = {
        isSystemUser = true;
        uid = 8070;
        group = "opennutrition";
      };
      groups.opennutrition.gid = 8070;
    };

    sylveon.services.postgres.databases = [ "opennutrition" ];

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0750 ${user.name} ${user.group} -"
    ];

    virtualisation.oci-containers.containers.opennutrition = {
      image = "ghcr.io/duartesantos8/opennutrition:0.3.3";
      user = "${toString user.uid}:${toString config.users.groups.opennutrition.gid}";
      ports = [ "${cfg.host}:${toString cfg.port}:3000" ];

      environment = {
        APP_URL = "https://${cfg.domain}";

        TRUST_PROXY = "true";
        REGISTRATION_OPEN = "true";
        AI_PROVIDER = "none";
        OFF_USER_AGENT = "openNutrition/0.3.3 (self-hosted)";

        DATABASE_URL = "postgres:///opennutrition";
        PGHOST = "/run/postgresql";
        PGUSER = "opennutrition";
      };

      volumes = [
        "${cfg.dataDir}:/data"
        "/run/postgresql:/run/postgresql"
      ];
    };

    systemd.services."${config.virtualisation.oci-containers.backend}-opennutrition" = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
