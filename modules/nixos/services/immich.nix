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

  cfg = config.sylveon.services.immich;
in
{

  options.sylveon.services.immich = mkService config "immich" { 
    port = 2283; 
    proxy = {
      websockets = true;
      extraConfig = ''
        client_max_body_size 50000M;

        proxy_read_timeout 600s;
        proxy_send_timeout 600s;
        send_timeout       600s;
      '';
    };
  };

  config = mkIf cfg.enable {
    # declare the kanidm secret again so that we have access to it on devices
    # that dont run on kanidm
    age.secrets.kanidm-oauth2-immich = mkSecret {
      file = "kanidm-oauth2-immich";
      owner = "immich";
    };

    services = {
      immich = {
        enable = true;
        inherit (cfg) host port;

        # no gpu accelaration cuz no gpu

        mediaLocation = cfg.dataDir;

        settings = {
          server = {
            externalDomain = "https://${cfg.domain}";
            loginPageMessage = "";
            publicUsers = false;
          };

          storageTemplate = {
            enabled = true;
            hashVerificationEnabled = true;
            template = "{{y}}/{{y}}-{{MM}}-{{dd}}/{{filename}}";
          };

          oauth = {
            enabled = true;
            autoLaunch = false;
            autoRegister = true;
            buttonText = "Login with Kanidm";
            
            issuerUrl = "https://${config.sylveon.services.kanidm.domain}/oauth2/openid/immich";
            clientId = "immich";
            clientSecret._secret = config.age.secrets.kanidm-oauth2-immich.path;
            
            scope = "openid email profile";

            roleClaim = "immich_role";
            signingAlgorithm = "ES256";

            storageLabelClaim = "preferred_username";
            storageQuotaClaim = "immich_quota";
            
            mobileOverrideEnabled = true;
            mobileRedirectUri = "https://${cfg.domain}/api/oauth/mobile-redirect";
          };
        };

      };
    };
  };
}
