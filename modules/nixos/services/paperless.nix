{
  lib,
  config,
  self,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.paperless;
in
{

  options.sylveon.services.paperless = mkService config "paperless" { port = 28981; };



  config = mkIf cfg.enable {
    services = {
      paperless = {
        enable = true;
        inherit (cfg) port dataDir domain;

        address = cfg.host;
        
        configureTika = true;
      };
    };
  };
}
