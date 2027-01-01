{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) mkIf trim;

  harmonia = config.sylveon.services.harmonia;
in
{
  # add my own build caches
  # cache.nixos.org gets added automatically
  nix.settings = mkIf (!harmonia.enable) {
    extra-substituters = [ "http://${harmonia.domain}" ];

    # generated from the harmonia services
    trusted-public-keys = [ (trim (builtins.readFile "${self}/secrets/harmonia-key.pub")) ];

    initial-connect-timeout = 3;
    max-connect-timeout = 3;
    download-attempts = 2;
    fallback = true;
  };
}
