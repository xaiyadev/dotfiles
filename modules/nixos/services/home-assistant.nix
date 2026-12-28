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
          # login
          auth_oidc 

          # devices
          xiaomi_home
          (pkgs.buildHomeAssistantComponent rec {
            owner = "mx5gr";
            domain = "hp_ilo";
            version = "2026.3.2";
            
            src = pkgs.fetchFromGitHub {
              inherit owner;
              repo = "ha-hp_ilo-revamped";
              tag = version;
              hash = "sha256-C9II5Pkuoy+qedVXd/weNzIkC4VTIoLHetSOH6S0zw0=";
            };
            
            dependencies = [ pkgs.home-assistant.python3Packages.python-hpilo ];
          })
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

        # Required for matter over thread with the ZBT-2
        "homeassistant_connect_zbt2"
        "matter"
        "otbr"
        "thread"

        # devices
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

    # add zbt-2 support
    services.openthread-border-router = {
      enable = true;
      backboneInterfaces = [ "eno1" ];

      ## change depending on your device
      radio = {
        device = "/dev/serial/by-id/usb-Nabu_Casa_ZBT-2_689DD2C26308-if00";  
        baudRate = 460800;
      };
    };

    # open ports for zbt-2 devices
    networking.firewall = {
      allowedUDPPorts = [ 5353 ];
      trustedInterfaces = [ "wpan0" ];
    };

    # create matter server for comunication with matter devices
    services.matterjs-server.enable = true;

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
