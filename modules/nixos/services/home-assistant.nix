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

  options.sylveon.services.home-assistant = mkService config "home-assistant" rec {
    port = 8123;
    domain = "apricot:${toString port}";
  };

  config = mkIf cfg.enable {
    sylveon.services.postgres.databases = [ "hass" ];

    services.home-assistant = {
      enable = true;
      configDir = cfg.dataDir;
      
      # python3 packages as a function here
      extraPackages = ps: [ ps.psycopg2 ];

      customComponents = 
        with pkgs.home-assistant-custom-components; 
        [ 
          auth_oidc 
        ];

      customLovelaceModules = 
        with pkgs.home-assistant-custom-lovelace-modules; 
        [
          apexcharts-card
        ];

      extraComponents = [
        # own services
        "immich"
        "paperless_ngx"
        "tailscale"

        "playstation_network"
        "mqtt"
        "alexa_devices"
        "webostv" # LG TVs
        
        # calendars
        "workday"
        "holiday"
        "caldav"

        # etc.
        "systemmonitor"
        "music_assistant"
        "met" # weather
        "proximity"

        "command_line"
        # "fritz" -- dont have access to it
      ];

      config = {
        default_config = { };

        "automation ui" = "!include automations.yaml";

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

    # create base-files for specific modules
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0700 hass hass -"
      "f ${cfg.dataDir}/automations.yaml 0644 hass hass"
    ];

    systemd.services.home-assistant = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
