{ 
  config, 
  lib, 
  self,
  ... 
}:
let
  inherit (lib.options) 
    mkOption
    mkEnableOption
    ;

  inherit (lib.modules) 
    mkIf
    mkDefault
    ;

  inherit (lib.types) 
    submodule
    attrsOf
    ;

  cfg = config.sylveon.services.nginx;
in
{
  # taken from: 
  # https://github.com/getchoo/borealis/blob/6e5ad4fb14a0de172c64e0d6a9d6f63ed7df88e6/modules/nixos/mixins/nginx.nix
  options = {
    sylveon.services.nginx.enable = mkEnableOption "nginx";

    services.nginx.virtualHosts = mkOption {
      type = attrsOf (
        submodule {
          config = {
            enableACME = mkDefault true;
            forceSSL = mkDefault true;
          };
        }
      );
    };
  };

  config = mkIf cfg.enable {
    users.users.nginx.extraGroups = [ "acme" ];
    networking.firewall.allowedTCPPorts = [ 80 443 ];

    security.acme = {
      acceptTerms = true;
      defaults.email = "d.schumin@proton.me";
    };

    services.nginx = {
      enable = true;

      recommendedBrotliSettings = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      experimentalZstdSettings = true;
    };
  };
}
