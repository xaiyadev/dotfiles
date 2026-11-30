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
    hasSuffix
    attrNames
    concatStringsSep
    ;

  cfg = config.sylveon.services.share;

  hostname = "share.xaiya.dev";

  # ready-made nginx config for services that need more than a plain link, used with `preset = "<name>"`
  # `name` is the name of the link, so the preset knows under which address it lives
  presets = {
    # only files, a folder would answer with the list of everything inside it
    files = _: {
      config = ''
        if ($uri !~ "\.[A-Za-z0-9]+$") {
          return 404;
        }

        # a folder with a dot in its name still gets through: this makes the webdav server only describe the folder itself
        proxy_set_header Depth 0;
      '';
    };

    # shared links of immich, answered by the immich-public-proxy
    immich = name: {
      methods = "GET POST"; # the password of a share and the zip download are sent with POST

      # the proxy only knows itself as /share/, so that address is renamed in everything it answers
      config = ''
        proxy_set_header Accept-Encoding "";
        sub_filter_types text/css text/javascript application/javascript application/json;
        sub_filter_once off;
        sub_filter '/share/' '/${name}';
        proxy_redirect /share/ /${name};
      '';
    };

    # recipes of kitchenowl with the visibility "link" or "public"
    kitchenowl =
      name:
      let
        # the recipe page is a web app: only the page, its own files and the api calls for a recipe are passed on
        # the login and everything else of kitchenowl stays unreachable
        allowed = concatStringsSep "|" [
          "recipe/[0-9]+"
          "api/(recipe/[0-9]+|upload/.+|health/.+|onboarding)"
          "index\\.html"
          "flutter[a-z_]*\\.js"
          "main\\.dart\\.js"
          "manifest\\.json"
          "version\\.json"
          "favicon\\.(ico|png)"
          "(assets|canvaskit|icons)/.+"
        ];
      in
      {
        config = ''
          if ($uri !~ "^/${name}(${allowed})$") {
            return 404;
          }

          # tell the app that it lives in a subfolder, it then loads its files and its api from there
          proxy_set_header Accept-Encoding "";
          sub_filter '<base href="/">' '<base href="/${name}">';
        '';
      };
  };
in
{

  options.sylveon.services.share = {
    enable = mkEnableOption "public read-only links to services inside the tailnet";

    # every link is reachable under https://share.xaiya.dev/<name>
    # a name ending with a slash shares everything below the path, otherwise only the path itself
    links = mkOption {
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            host = mkOption { type = types.str; }; # the service on apricot, e.g. dav.xaiya.dev
            path = mkOption { type = types.str; }; # what to share from it

            # one of the ready-made configs from above
            preset = mkOption {
              type = types.nullOr (types.enum (attrNames presets));
              default = null;
            };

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
        let
          preset = {
            methods = "GET";
            config = "";
          }
          // (if link.preset == null then { } else presets.${link.preset} name);
        in
        nameValuePair (if hasSuffix "/" name then "/${name}" else "= /${name}") {
          proxyPass = "https://100.111.243.3${link.path}";
          recommendedProxySettings = false; # would send our own hostname to apricot

          extraConfig = ''
            # shares are read-only
            limit_except ${preset.methods} {
              deny all;
            }

            proxy_set_header Host ${link.host};

            ${preset.config}
            ${link.extraConfig}
          '';
        }
      ) cfg.links;
    };
  };
}
