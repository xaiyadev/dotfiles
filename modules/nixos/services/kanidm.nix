{
  lib,
  pkgs,
  self,
  config,
  ...
}:
let
  inherit (lib) 
    mkIf
    mkMerge
    listToAttrs
    nameValuePair
    ;
  inherit (self.lib.modules) 
    mkService 
    mkSecret
    ;

  cfg = config.sylveon.services.kanidm;
  cfg' = config.sylveon.services;

  certDir = config.security.acme.certs.${cfg.domain}.directory;
  certs = config.security.acme.certs.${cfg.domain};
in
{
  options.sylveon.services.kanidm = mkService config "sso" { port = 8443; };

  config = mkMerge [
    (let
      # generate secrets based on the given services
      services = [ "immich" "paperless" "kitchenowl" "pds" "wakatime" ];
      mkClientSecret = name: nameValuePair "kanidm-oauth2-${name}" (
        mkIf (cfg.enable || cfg'.${name}.enable) (mkSecret {
          file = "kanidm-oauth2-${name}";
          generator.script = "alnum";
          mode = "440";
          owner = mkIf cfg.enable "kanidm";
        })
      );
    in
    {
      # generate all given secrets
      age.secrets = listToAttrs (map mkClientSecret services);
    })

    (mkIf cfg.enable {
      services = {
        kanidm = {
          # has to be an explicit version, upgrades are one version at a time
          package = pkgs.kanidmWithSecretProvisioning_1_12;
          
          server = {
            enable = true;
          
            settings = {
              version = "2";
              inherit (cfg) domain;

              origin = "https://${cfg.domain}";
              bindaddress = "${cfg.host}:${toString cfg.port}";

              tls_chain = "${certDir}/fullchain.pem";
              tls_key = "${certDir}/key.pem";

              online_backup.versions = 7;
            };
          };
          
          provision = {
            enable = true;
          
            persons = {
              xaiya = {
                displayName = "xaiya";
                legalName = "xaiya";
          
                mailAddresses = [ "me@xaiya.dev" ];
                groups = [
                  "immich.access"
                  "immich.admins"
                  "paperless.access"
                  "kitchenowl.access"
                  "pds.access"
                  "wakatime.access"
                  "home-assistant.access"
                  "home-assistant.admins"
                ];
              };
          
              sadie = {
                displayName = "sadie";
                legalName = "sadie";
                mailAddresses = [ "sadieadler213@gmail.com" ];
                groups = [
                  "immich.access"
                  "paperless.access"
                  "kitchenowl.access"
                  "pds.access"
                  "wakatime.access"
                  "home-assistant.access"
                ];
              };
            };
          
            groups = {
              "immich.access" = {};
              "immich.admins" = {};
              "paperless.access" = {};
              "kitchenowl.access" = {};
              "pds.access" = {};
              "wakatime.access" = {};
              "home-assistant.access" = {};
              "home-assistant.admins" = {};
            };
          
            systems.oauth2 = {
              immich = {
                displayName = "Immich";
                imageFile = pkgs.fetchurl {
                  url = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons@d4b500dc40a8e1043b1581cabb7208892cf35472/svg/immich.svg";
                  hash = "sha256-pdSkOJnmP/x+lyRgNPf2PN/cQQqoA8VxPVRSkGAcTYk=";
                };
          
                originUrl = [
                  "https://${cfg'.immich.domain}/auth/login"
                  "https://${cfg'.immich.domain}/api/oauth/mobile-redirect"
                ];
          
                originLanding = "https://${cfg'.immich.domain}/";
                basicSecretFile = config.age.secrets.kanidm-oauth2-immich.path;
                preferShortUsername = true;
      
                scopeMaps."immich.access" = [
                  "openid"
                  "email"
                  "profile"
                ];
          
                claimMaps.immich_role = {
                  joinType = "array";
                  valuesByGroup = {
                    "immich.access" = [ "user" ];
                    "immich.admins" = [ "admin" ];
                  };
                };
              };
      
              paperless = {
                displayName = "Paperless";
      
                originUrl = "https://${cfg'.paperless.domain}/accounts/oidc/kanidm/login/callback/";
                originLanding = "https://${cfg'.paperless.domain}/";
                basicSecretFile = config.age.secrets.kanidm-oauth2-paperless.path;
                preferShortUsername = true;
      
                scopeMaps."paperless.access" = [
                  "openid"
                  "email"
                  "profile"
                ];
              };
      
              kitchenowl = {
                displayName = "KitchenOwl";
      
                originUrl = [
                  "https://${cfg'.kitchenowl.domain}/signin/redirect"
                  "kitchenowl:/signin/redirect"
                ];
      
                originLanding = "https://${cfg'.kitchenowl.domain}/";
                basicSecretFile = config.age.secrets.kanidm-oauth2-kitchenowl.path;
                preferShortUsername = true;
      
                scopeMaps."kitchenowl.access" = [
                  "openid"
                  "email"
                  "profile"
                ];
              };
      
              pds = {
                displayName = "PDS";
      
                originUrl = "https://${cfg'.pds.domain}/oauth/sso/callback";
                originLanding = "https://${cfg'.pds.domain}/";
                basicSecretFile = config.age.secrets.kanidm-oauth2-pds.path;
                preferShortUsername = true;
      
                scopeMaps."pds.access" = [
                  "openid"
                  "email"
                  "profile"
                ];
              };

              wakatime = {
                displayName = "Wakatime";

                originUrl = "https://${cfg'.wakatime.domain}/oidc/kanidm/callback";
                originLanding = "https://${cfg'.wakatime.domain}/";
                basicSecretFile = config.age.secrets.kanidm-oauth2-wakatime.path;
                preferShortUsername = true;
                allowInsecureClientDisablePkce = true;

                scopeMaps."wakatime.access" = [
                  "openid"
                  "email"
                  "profile"
                ];
              };

              home-assistant = {
                displayName = "Home Assistant";

                originUrl = "http://${cfg'.home-assistant.domain}/auth/oidc/callback";
                originLanding = "http://${cfg'.home-assistant.domain}/";
                public = true;
                preferShortUsername = true;

                scopeMaps."home-assistant.access" = [
                  "openid"
                  "email"
                  "profile"
                ];

                claimMaps.home_assistant_role = {
                  joinType = "array";
                  valuesByGroup."home-assistant.admins" = [ "admin" ];
                };
              };
            };
          };
        };
      
        nginx.virtualHosts.${cfg.domain} = {
          locations."/".proxyPass = "https://${config.services.kanidm.server.settings.bindaddress}";
        };
      };
      
      security.acme.certs.${cfg.domain}.reloadServices = [ "kanidm.service" ];
      
      systemd.services.kanidm = {
        after = [ "acme-${cfg.domain}.service" ];
        serviceConfig = {
          RestartSec = "60";
          SupplementaryGroups = [ certs.group ];
          BindReadOnlyPaths = [ certDir ];
        };
      };
    })
  ];
}

