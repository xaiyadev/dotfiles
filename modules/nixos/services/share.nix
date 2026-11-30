{
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    mapAttrs'
    nameValuePair
    ;

  cfg = config.sylveon.services.share;

  hostname = "share.xaiya.dev";
in
{

  options.sylveon.services.share = {
    enable = mkEnableOption "public read-only links to services inside the tailnet";

    # every link is reachable under https://share.xaiya.dev/<name>
    links = mkOption {
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            host = mkOption { type = types.str; }; # the service on apricot, e.g. dav.xaiya.dev
            path = mkOption { type = types.str; }; # what to share from it

            extraConfig = mkOption {
              type = types.lines;
              default = "";
            };
          };
        }
      );
    };
  };

  config = mkIf cfg.enable {
    # own cert, the wildcard only exists inside the tailnet
    security.acme.certs.${hostname} = { };

    services.nginx.virtualHosts.${hostname} = {
      useACMEHost = hostname;
      forceSSL = true;

      locations = mapAttrs' (
        name: link:
        nameValuePair "= /${name}" {
          proxyPass = "https://100.111.243.3"; # nginx of apricot
          recommendedProxySettings = false; # would send our own hostname to apricot

          extraConfig = ''
            # shares are read-only
            limit_except GET {
              deny all;
            }

            rewrite ^ ${link.path} break;
            proxy_set_header Host ${link.host};

            ${link.extraConfig}
          '';
        }
      ) cfg.links;
    };
  };
}
