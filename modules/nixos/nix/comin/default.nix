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
in
{
  imports = [ inputs.comin.nixosModules.comin ];

  # we want comin to run on every host we have; meaning its enabled by default
  options.sylveon.comin.enable = mkEnableOption "automatic deployments from the git repository" // { default = true; };

  config = mkIf cfg.enable {
    services.comin = {
      enable = true;
      desktop.enable = profiles.graphical.enable;

      package = inputs'.comin.packages.comin;

      remotes = [
        {
          name = "origin";
          # might get moved to tangled TODO
          url = "https://github.com/xaiyadev/dotfiles.git";
          branches.main.name = "stable";
        }
      ];

      gpgPublicKeyPaths = [ "${./gpg-signing.asc}" ];

      buildAttemptsLimit = 3;

      grpc.unix_socket_group = "wheel";
      exporter.listen_address = "127.0.0.1";
    };
  };
}
