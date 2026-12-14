{
  lib,
  pkgs,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.home-assistant;
  kanidm = config.sylveon.services.kanidm;
in
{

  options.sylveon.services.home-assistant = mkService config "home-assistant" {
    port = 8123;
    domain = "apricot:8123";
  };

  config = mkIf cfg.enable {
    sylveon.services.postgres.databases = [ "hass" ];

    services.home-assistant = {
      enable = true;
      configDir = cfg.dataDir;
      
      # python3 packages as a function here
      extraPackages = ps: [ ps.psycopg2 ];

      customComponents = [ 
        pkgs.home-assistant-custom-components.auth_oidc 
      ];

      extraComponents = [
        # own services
        "immich"
        "paperless_ngx"
        
        # calendars
        "workday"
        "holiday"
        "caldav"

        # etc.
        "systemmonitor"
        # "fritz" -- dont have access to it
      ];

      config = {

        default_config = { };

        homeassistant = {
          name = "Home";
          time_zone = "Europe/Berlin";
          unit_system = "metric";

          internal_url = "http://${cfg.domain}";
          external_url = "http://${cfg.domain}";
        };

        recorder.db_url = "postgresql://@/hass";

        auth_oidc = {
          client_id = "home-assistant";
          discovery_url = "https://${kanidm.domain}/oauth2/openid/home-assistant/.well-known/openid-configuration";
          display_name = "Kanidm";
          id_token_signing_alg = "ES256";

          claims.groups = "home_assistant_role";
          roles.admin = "admin";

          features = {
            automatic_user_linking = true;
            automatic_person_creation = true;
            include_groups_scope = false;
          };
        };
      };
    };

    systemd.services.home-assistant = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
