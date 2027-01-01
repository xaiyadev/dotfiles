{ config, pkgs, lib,... }: 
let 
  inherit (lib) mkIf;

  profiles = config.sylveon.profiles;
in
{

  imports = [
    ./age.nix # secret files management
    ./pam.nix # login fluff
    ./gpg.nix # signing fluff
    ./sudo.nix # set up sudo configuration
  ];

  config = mkIf profiles.graphical.enable {
    # install keepassxc globaly for polkit to find it, only install it on graphical devices
    sylveon.packages = { inherit (pkgs) keepassxc; };
  };
}
