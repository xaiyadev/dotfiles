{
  lib,
  config,
  inputs,
  inputs',
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.comin;

  profiles = config.sylveon.profiles;
  harmonia = config.sylveon.services.harmonia;
in
{
  imports = [ inputs.comin.nixosModules.comin ];

  options.sylveon.comin.enable = mkEnableOption "automatic deployments from the git repository" // { default = true; };

  config = mkIf cfg.enable {
    services.comin = {
      enable = true;
      desktop.enable = profiles.graphical.enable;

      package = inputs'.comin.packages.comin;

      remotes = [
        {
          name = "origin";
          url = "https://github.com/xaiyadev/dotfiles.git";
          branches.main.name = "stable";
        }
      ];

      # sign packages; blocks if the key is wrong when the other systems build
      gpgPublicKeyPaths = [ "${./gpg-signing.asc}" ];

      buildAttemptsLimit = 3;

      # wait till harmonia build our systems (we just wait for ~30min) then deploy
      # servers running harmonia doesnt have to wait because it builds themself
      buildConfirmer = mkIf (!harmonia.enable) {
        mode = "auto";
        autoconfirm_duration = 1800;
      };

      grpc.unix_socket_group = "wheel";
      exporter.listen_address = "127.0.0.1";
    };
  };
}
