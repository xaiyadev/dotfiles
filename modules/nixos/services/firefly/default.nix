{
  lib,
  self,
  config,
  ...
}:
let
  inherit (self.lib.modules) mkService;
  inherit (lib) mkIf;

  cfg = config.sylveon.services.firefly;
  firefly = config.services.firefly-iii;

  hostname = config.networking.hostName;
in
{

  # import german banks information
  imports = [ ./fints.nix ];

  options.sylveon.services.firefly = mkService config "firefly" rec { 
    port = 8050; 
    domain = "apricot:${toString port}";
    dataDir = "/mnt/storage/services/firefly-iii";
  };



  config = mkIf cfg.enable {
    age.secrets.firefly-app-key = {
      rekeyFile = "${self}/secrets/firefly-app-key.age";
      owner = firefly.user;

      generator.script = 
        { pkgs, ... }: ''echo "base64:$(${pkgs.openssl}/bin/openssl rand -base64 32)" '';
    };

    sylveon.services.postgres.databases = [ firefly.user ];

    services = {
      firefly-iii = {
        enable = true;
        inherit (cfg) dataDir;

        # firefly is served weirdly; it needs its own nginx proxy/webserver infornt of it
        enableNginx = true;
        virtualHost = hostname;

        settings = {
          # global app settings
          APP_URL = "http://${cfg.domain}";
          APP_ENV = "production";
          APP_KEY_FILE = config.age.secrets.firefly-app-key.path;

          # timezones/local
          TZ = "Europe/Berlin";
          DEFAULT_LANGUAGE = "en_EN";

          # database
          DB_CONNECTION = "pgsql";
          DB_DATABASE = firefly.user;
          DB_USERNAME = firefly.user;
        };
      };

      # we dont wanna publicy firefly so lets remove the SSL ceritificate needince
      nginx.virtualHosts.${hostname} = {
        enableACME = false;
        forceSSL = false;

        # set the correct port and addrr
        listen = [ { addr = cfg.host; inherit (cfg) port; } ];
      };

    };
  };
}
