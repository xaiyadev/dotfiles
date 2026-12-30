{ lib, pkgs, config, osConfig, ... }:
let
  inherit (lib) 
    mkOption 
    mkIf
   ;

  inherit (lib.types) bool;

  inherit (config.sylveon.programs) music-players;
  cfg = config.sylveon.programs.multi-scrobbler;
in {

  options.sylveon.programs.multi-scrobbler.enable = mkOption {
    type = bool;
    default = (music-players != null && builtins.elem "tidal" music-players);
    description = ''
      Enable multi-scrobbler (used for scrobbeling from SONE to tela.fm; could be extended for me if needed)
    '';
  };

  # if sone is installed also install the scrobbler (maybe someday multi-functional?)
  config = mkIf cfg.enable {
    systemd.user.services.multi-scrobbler = {

      Unit = {
        Description = "multi-scrobbler";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };

      Service = {
        ExecStart = lib.getExe pkgs.multi-scrobbler;
        Environment = [
          "TEALFM_IDENTIFIER=xaiya.dev"
          "TEALFM_ID=tealfm"

          "MPRIS_ID=sone"
          "MPRIS_WHITELIST=sone"
          "MPRIS_TRANSFORMS=native,musicbrainz" # split artists, then look the play up on MusicBrainz
          "MB_PRESETS=default,native,sensible,fields" #  prefer official album releases

          # the port is the users given uid
          # could be annoying if any other tool did it like that but oh well
          "PORT=1%U"

          "CONFIG_DIR=%S/multi-scrobbler"
        ];
        EnvironmentFile = osConfig.age.secrets."multi-scrobbler-env".path;
        StateDirectory = "multi-scrobbler";
        Restart = "on-failure";
        RestartSec = 10;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
