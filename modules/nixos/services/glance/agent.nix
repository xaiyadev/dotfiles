{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    ;

  cfg = config.sylveon.services.glance-agent;

  configFile = pkgs.writeText "agent.yml" (
    builtins.toJSON {
      server = {
        host = cfg.address;
        port = 27973;
      };
    }
  );
in
{
  options.sylveon.services.glance-agent = {
    enable = mkEnableOption "Glance agent (system stats for the dashboard)";

    address = mkOption {
      type = types.str;
      description = "Tailnet address to listen on, the agent is never bound to a public interface";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.glance-agent = {
      description = "Glance agent";

      wantedBy = [ "multi-user.target" ];
      after = [ "tailscaled.service" ];

      serviceConfig = {
        ExecStart = "${pkgs.glance-agent}/bin/agent -config ${configFile}";
        DynamicUser = true;

        Restart = "always";
        RestartSec = 5;
      };
    };
  };
}
