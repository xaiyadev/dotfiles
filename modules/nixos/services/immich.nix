{
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.services.immich;

  # shared links are opened through the share module on apple, see systems/apple
  shareUrl = "https://share.xaiya.dev";
in
{

  options.sylveon.services.immich.enable = mkEnableOption "Enable immich service";

  config = mkIf cfg.enable {
    services = {
      immich = {
        enable = true;

        host = "127.0.0.1";
        port = 2283;

        mediaLocation = "/mnt/storage/services/immich";

        settings.server.externalDomain = shareUrl;
      };

      # only serves what was shared with a link, never the login or the api of immich
      immich-public-proxy = {
        enable = true;
        port = 2284;

        immichUrl = "http://${config.services.immich.host}:${toString config.services.immich.port}";
        publicBaseUrl = shareUrl;
      };

      nginx.virtualHosts."photos-share.xaiya.dev" = {
        useACMEHost = "xaiya.dev";
        forceSSL = true;

        locations."/".proxyPass = "http://127.0.0.1:${toString config.services.immich-public-proxy.port}";
      };

      nginx.virtualHosts."photos.xaiya.dev" = {
        useACMEHost = "xaiya.dev";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://${config.services.immich.host}:${toString config.services.immich.port}";
          proxyWebsockets = true;
          recommendedProxySettings = true;

          extraConfig = ''
            client_max_body_size 50000M;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
            send_timeout         600s;
          '';
          };

        extraConfig = "proxy_ssl_server_name on;";
      };
    };
  };
}
