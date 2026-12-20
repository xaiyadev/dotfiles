{
  lib,
  config,
  inputs',
  ...
}:
let
  inherit (lib) mkIf;
  inherit (lib.lists) any;

  clients = config.sylveon.programs.game-clients;
in
{
  config = mkIf (clients != null && any (x: x == "drop") clients) {
    sylveon.packages = {
      inherit (inputs'.xaipkgs.packages) drop-app;
    };
  };
}
