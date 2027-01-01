{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules)
    mkService
    mkSecret
    ;
  inherit (lib) mkIf mkForce mapAttrsToList;

  cfg = config.sylveon.services.harmonia;

  # a list of all devices in this flake besides apricot
  others = removeAttrs self.nixosConfigurations [ config.networking.hostName ];
in
{

  options.sylveon.services.harmonia = mkService config "harmonia" rec {
    port = 5000;
    domain = "apricot:${toString port}";
  };

  config = mkIf cfg.enable {
    age.secrets.harmonia-key = mkSecret { file = "harmonia-key"; };

    services.harmonia.cache = {
      enable = true;

      # only allow signed caches to be sent to hosts
      signKeyPaths = [ config.age.secrets.harmonia-key.path ];

      settings.bind = "${cfg.host}:${toString cfg.port}";
    };

    # build all dependencies needed from the other systems 
    # (the others systems will build from it)
    system.extraDependencies = mapAttrsToList (_: host: host.config.system.build.toplevel) others;

    # put up comin build limit because it now builds *every* system
    services.comin.buildTimeout = 7200;

    # dont make nix be so bloateddddd when using harmonia
    nix.settings = {
      keep-derivations = mkForce false;
      keep-outputs = mkForce false;
    };
  };
}
