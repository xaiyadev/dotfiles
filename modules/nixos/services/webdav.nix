{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.webdav;
  webdav = config.services.webdav;
in
{

  options.sylveon.services.webdav = mkService config "webdav" rec {
    port = 6065;
    domain = "apricot:${toString port}";
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      # default direcotry
      "d ${cfg.dataDir} 0750 ${webdav.user} ${webdav.group} -"

      # opensaves needed directory
      "d ${cfg.dataDir}/games 0750 ${webdav.user} ${webdav.group} -"
      "d ${cfg.dataDir}/games/saves 0750 ${webdav.user} ${webdav.group} -"
    ];

    services.webdav = {
      enable = true;

      settings = {
        address = cfg.host;
        inherit (cfg) port;

        directory = cfg.dataDir;
        permissions = "RCUD";
      };
    };
  };
}
