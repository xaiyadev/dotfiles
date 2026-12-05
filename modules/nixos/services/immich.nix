{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.immich;
in
{

  options.sylveon.services.immich = mkService "immich" {
    port = 2283;
    host = "0.0.0.0";  
  };

  config = mkIf cfg.enable {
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
        };

      };
    };
  };
}
