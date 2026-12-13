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
  inherit (lib) mkIf;

  cfg = config.sylveon.services.glance;

  widgets = import ./widgets.nix { inherit lib config; };
in
{
  imports = [ ./agent.nix ];

  options.sylveon.services.glance = mkService config "glance" {
    port = 8280;
    domain = "dashboard.xaiya.dev";
  };

  config = mkIf cfg.enable {
    # needed keys: (IMMICH_API_KEY, PAPERLESS_KEY), TAILSCALE_API_KEY
    age.secrets.glance-env = mkSecret { file = "glance.env"; };

    services.glance = {
      enable = true;
      environmentFile = config.age.secrets.glance-env.path;

      settings = {
        server = {
          inherit (cfg) host port;
          assets-path = "${./assets}";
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
          (import ./pages/private.nix widgets)
          (import ./pages/public.nix widgets)
        ];
      };
    };
  };
}
