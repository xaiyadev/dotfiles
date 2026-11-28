{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) mkMerge mkIf mkEnableOption;

  cfg = config.sylveon.services.firefly.fints;
  cfg-firefly = config.sylveon.services.firefly;

  secret = config.age.secrets.firefly-fints-sparkasse;
  secret-savings = config.age.secrets.firefly-fints-sparkasse-savings;

  port = 8051;
  containerUnit = "${config.virtualisation.oci-containers.backend}-firefly-fints";
in
{
  options.sylveon.services.firefly.fints = {
    enable = mkEnableOption "FinTS importer for Firefly III (German Bank Account importer)" // { default = cfg-firefly.enable; };
    autoImport.enable = mkEnableOption "daily headless import through a systemd timer" // { default = true; };
  };

  config = mkMerge [
    (mkIf cfg.enable {
      # the entire importer configuration
      # see: https://github.com/bnw/firefly-iii-fints-importer/blob/master/data/configurations/example.json
      age.secrets.firefly-fints-sparkasse.rekeyFile =
        "${inputs.self}/secrets/firefly-fints-sparkasse.json.age";

      age.secrets.firefly-fints-sparkasse-savings.rekeyFile =
        "${inputs.self}/secrets/firefly-fints-sparkasse-savings.json.age";

      # let containers reach firefly through the host's nginx
      #  TODO: should this be moved?
      networking.firewall.interfaces."podman+".allowedTCPPorts = [ 443 ];

      # if nothing but the secret is changed, still restart it
      systemd.services.${containerUnit}.restartTriggers = [
        secret.file
        secret-savings.file
      ];

      virtualisation.oci-containers.containers.firefly-fints = {
        image = "docker.io/benkl/firefly-iii-fints-importer:latest";
        ports = [ "127.0.0.1:${toString port}:8080" ];

        # point firefly to the tailscale network (ip is the tailscale apricot ip)
        extraOptions = [ "--add-host=${config.services.firefly-iii.virtualHost}:100.111.243.3" ];

        volumes = [
          "${secret.path}:/app/configurations/sparkasse.json:ro"
          "${secret-savings.path}:/app/configurations/sparkasse-savings.json:ro"
        ];
      };
    })


    # automated cronjob/timer
    (mkIf (cfg.enable && cfg.autoImport.enable) {
      # script executer
      systemd.services.firefly-fints-import = mkIf cfg.autoImport.enable {
        description = "Import Sparkasse transactions into Firefly III";
    
        after = [ "${containerUnit}.service" ];
        requires = [ "${containerUnit}.service" ];
    
        serviceConfig.Type = "oneshot";

        script = ''
          ${pkgs.curl}/bin/curl --fail --silent --show-error \
            'http://127.0.0.1:${toString port}/?automate=true&config=sparkasse.json'

          ${pkgs.curl}/bin/curl --fail --silent --show-error \
            'http://127.0.0.1:${toString port}/?automate=true&config=sparkasse-savings.json'
        '';
      };
    
      # cronjob/timer for running multiple-times a day
      systemd.timers.firefly-fints-import = mkIf cfg.autoImport.enable {
        wantedBy = [ "timers.target" ];
    
        timerConfig = {
          OnCalendar = "*-*-* 06,13,19:00";
          Persistent = true;
        };
      };
    })
  ];
}
