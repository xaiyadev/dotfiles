{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.services.glance;
  glance = config.services.glance;

  hostname = "dashboard.xaiya.dev";

  widgets = import ./widgets.nix lib;
in
{
  imports = [ ./agent.nix ];

  options.sylveon.services.glance.enable = mkEnableOption "Glance dashboard";

  config = mkIf cfg.enable {
    # IMMICH_API_KEY, PAPERLESS_KEY, TAILSCALE_API_KEY
    age.secrets.glance-env.rekeyFile = "${self}/secrets/glance.env.age";

    # glance calls the private services by name, they only exist inside the tailnet
    networking.hosts."100.111.243.3" = [
      "photos.xaiya.dev"
      "paperless.xaiya.dev"
      "firefly.xaiya.dev"
      "kitchen.xaiya.dev"
      "files.xaiya.dev"
      "dav.xaiya.dev"
    ];

    services = {
      glance = {
        enable = true;
        environmentFile = config.age.secrets.glance-env.path;

        settings = {
          server = {
            port = 8280;
            assets-path = "${./assets}"; # own stylesheet
          };

          # catppuccin mocha, flamingo accent
          theme = {
            background-color = "240 21 15";
            contrast-multiplier = 1.2;
            primary-color = "0 59 88";
            positive-color = "115 54 76";
            negative-color = "347 70 65";

            custom-css-file = "/assets/style.css";
          };

          pages = [
            (import ./private.nix widgets)
            (import ./public.nix widgets)
          ];
        };
      };

      nginx.virtualHosts.${hostname} = {
        useACMEHost = "xaiya.dev";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://${glance.settings.server.host}:${builtins.toString glance.settings.server.port}";
        };

        extraConfig = "proxy_ssl_server_name on;";
      };
    };
  };
}
