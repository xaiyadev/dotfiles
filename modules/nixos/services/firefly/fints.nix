{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) 
    mkMerge 
    mkIf 
    mkEnableOption
    mkOption
    ;

  inherit (lib.types) number;

  cfg = config.sylveon.services.firefly.fints;
  cfg-firefly = config.sylveon.services.firefly;

  secret = config.age.secrets.firefly-fints-sparkasse;

  container = "${config.virtualisation.oci-containers.backend}-firefly-fints";
in
{
  options.sylveon.services.firefly.fints = {
    enable = mkEnableOption "FinTS importer for Firefly III (German Bank Account importer)" // { default = cfg-firefly.enable; };
    port = mkOption {
      type = number;
      default = 8051;
      description = ''The outside port of the fints docker container'';
    };

    autoImport.enable = mkEnableOption "daily headless import through a systemd timer" // { default = true; };
  };

  config = mkMerge [
    (mkIf cfg.enable {
      # the entire importer configuration
      # see: https://github.com/bnw/firefly-iii-fints-importer/blob/master/data/configurations/example.json
      age.secrets.firefly-fints-sparkasse.rekeyFile =
        "${inputs.self}/secrets/firefly-fints-sparkasse.json.age";

      # allow the firefly nginx proxy to talk with the fints
      networking.firewall.interfaces."podman+".allowedTCPPorts = [ cfg-firefly.port ];
      # always restart after the secret (config) has changed
      systemd.services.${container}.restartTriggers = [ secret.file ];

      virtualisation.oci-containers.containers.firefly-fints = {
        image = "docker.io/benkl/firefly-iii-fints-importer:latest";
        ports = [ "127.0.0.1:${toString cfg.port}:8080" ];

        volumes = [ "${secret.path}:/data/configurations/sparkasse.json:ro" ];
      };
    })


    # automated cronjob/timer
    (mkIf (cfg.enable && cfg.autoImport.enable) {
      # script executer
      systemd.services.firefly-fints-import = mkIf cfg.autoImport.enable {
        description = "Import Sparkasse transactions into Firefly III";
    
        after = [ "${container}.service" ];
        requires = [ "${container}.service" ];
    
        serviceConfig.Type = "oneshot";

        # run a request to our fints docker service
        # wait until the output returns 'Import finished' then close it
        script = ''
          ${pkgs.curl}/bin/curl -fsS --max-time 300 \
            'http://127.0.0.1:${toString cfg.port}/?automate=true&config=sparkasse.json' \
            | grep -q 'Import finished'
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
