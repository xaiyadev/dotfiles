{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf;
  inherit (lib.lists) any;

  clients = config.sylveon.programs.games.clients;
in
{
  config = mkIf (clients != null && any (x: x == "steam") clients) {
    sylveon.packages = {
      inherit (pkgs) gamescope;

      steam = pkgs.steam.override { 
        extraEnv = { DRI_PRIME = "1"; }; 
      };
    };
  };
}
