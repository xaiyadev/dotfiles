{
  lib,
  pkgs,
  config,
  inputs',
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    getExe
    ;
  inherit (lib.lists) any;
  inherit (lib.types) str;

  clients = config.sylveon.programs.games.clients;
  cfg = config.sylveon.programs.games.opensave;

  # we are calling the package a couple of times
  inherit (inputs'.xaipkgs.packages) opensave;
in
{
  options.sylveon.programs.games.opensave = {
    url = mkOption {
      type = str;
      default = "http://apricot:6065/games/saves/";
      description = ''
        WebDAV address the save versions are uploaded to.
      '';
    };
  };

  # if any client is active we want to sync them in our server
  config = mkIf (clients != null && any (x: x != null) clients) {
    # install the package
    sylveon.packages = { inherit opensave; };

    # create the daemon for background tasks 
    # and setup
    systemd.user.services.opensave-daemon = {
      Unit = {
        Description = "OpenSave sync daemon";
      };

      Service = {
        ExecStart = "${getExe opensave} daemon start";

        # configure the webdav connection we need for this server
        # having a 5 sec wait is goo because otherwise the service might not be online
        ExecStartPost = [
          "${pkgs.coreutils}/bin/sleep 5" 
          "-${getExe opensave} cloud setup webdav --url ${cfg.url}"
        ];

        Restart = "on-failure";
        RestartSec = "10s";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
