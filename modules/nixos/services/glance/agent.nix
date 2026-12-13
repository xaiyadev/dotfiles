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

  cfg = config.sylveon.services.glance-agent;

  configFile = pkgs.writeText "agent.yml" (
    builtins.toJSON {
      server = {
        inherit (cfg) host port;
      };
    }
  );
in
{
  options.sylveon.services.glance-agent = mkService config "glance-agent" {
    port = 27973;
    host = "0.0.0.0";
    domain = "apple:27973";
  };

  config = mkIf cfg.enable {
    systemd.services.glance-agent = {
      description = "Glance agent";

      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        ExecStart = "${pkgs.glance-agent}/bin/agent -config ${configFile}";
        DynamicUser = true;

        Restart = "always";
        RestartSec = 5;
      };
    };
  };
}
