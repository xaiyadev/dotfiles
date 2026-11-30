{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.services.radicale;
  radicale = config.services.radicale;

  hostname = "dav.xaiya.dev";
  port = 5232;
  dataDir = "/mnt/storage/services/radicale";
in
{

  options.sylveon.services.radicale.enable = mkEnableOption "Radicale CalDAV and CardDAV server";

  config = mkIf cfg.enable {
    systemd.services.radicale-storage = {
      requiredBy = [ "radicale.service" ];
      before = [ "radicale.service" ];

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.coreutils}/bin/install -d -m 0750 -o ${radicale.user} -g ${radicale.group} ${radicale.settings.storage.filesystem_folder}";
      };
    };

    services = {
      radicale = {
        enable = true;

        settings = {
          server.hosts = [ "127.0.0.1:${builtins.toString port}" ];

          # the username decideds which calendar it will show 
          auth.type = "none";

          storage.filesystem_folder = "${dataDir}/collections";
        };
      };

      nginx.virtualHosts.${hostname} = {
        useACMEHost = "xaiya.dev";
        forceSSL = true;

        locations."/".proxyPass = "http://127.0.0.1:${builtins.toString port}";
        extraConfig = "proxy_ssl_server_name on;";
      };
    };
  };
}
