{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.services.firefly;
  firefly = config.services.firefly-iii;

  hostname = "firefly.xaiya.dev";
in
{

  options.sylveon.services.firefly.enable = mkEnableOption "Firefly III personal finance manager";

  config = mkIf cfg.enable {
    # generating APP_KEY (32 random bytes, laravel base64 format)
    age.secrets.firefly-app-key = {
      rekeyFile = "${self}/secrets/firefly-app-key.age";
      owner = firefly.user;

      generator.script = { pkgs, ... }: ''echo "base64:$(${pkgs.openssl}/bin/openssl rand -base64 32)" '';
    };

    # fix 'Firefly III is unable to format monetary' bug
    #  TODO: move?
    i18n.extraLocales = [ "en_GB.UTF-8/UTF-8" ];

    services = {
      firefly-iii = {
        enable = true;

        dataDir = "/mnt/storage/services/firefly-iii";

        # served by php-fpm, the module creates the virtualHost for us
        enableNginx = true;
        virtualHost = hostname;

        settings = {
          APP_ENV = "production";
          APP_KEY_FILE = config.age.secrets.firefly-app-key.path;

          TZ = "Europe/Berlin";
          DEFAULT_LANGUAGE = "en_EN";
        };
      };

      nginx.virtualHosts.${hostname} = {
        useACMEHost = "xaiya.dev";
        forceSSL = true;
      };
    };
  };
}
