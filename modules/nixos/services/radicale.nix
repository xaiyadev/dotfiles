{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.radicale;
  radicale = config.services.radicale;
in
{

  options.sylveon.services.radicale = mkService config "radicale" {
    port = 5232;
    domain = "apricot:5232";
  };

  config = mkIf cfg.enable {
    # create the needed folders
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0750 ${radicale.user} ${radicale.group} -"
    ];

    services.radicale = {
      enable = true;

      settings = {
        server.hosts = [ "${cfg.host}:${toString cfg.port}" ];
        auth.type = "none";

        storage.filesystem_folder = cfg.dataDir;
      };
    };
  };
}
