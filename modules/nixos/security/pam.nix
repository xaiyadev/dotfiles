{ lib, config, pkgs, ... }:
let
  inherit (lib) 
    mkIf
    trim
    concatMapStringsSep
    ;

  key = trim (builtins.readFile ./keys/u2f_key);

  users = config.sylveon.users;
  yubikeyCfg = config.sylveon.hardware.yubikey;

  profiles = config.sylveon.profiles;
in
{
  config = {
    # login requests
    security.soteria.enable = profiles.graphical.enable;

    # Allow swaylock to also unlock the screen
    security.pam = {
      # an inserted yubikey is enough; without it we always ask for a password
      u2f = mkIf yubikeyCfg.enable {
        enable = true;
        settings = {
          cue = true;
          origin = "pam://sylveon";
          userpresence = "0"; # no touch needed
          
          # for every user generate the key
          authfile = pkgs.writeText "u2f_keys" (concatMapStringsSep "\n" (user: user + key) users);
        };
      };
    
      services = {
        # lets swaylock unlock the screen with the yubikey or passowrd
        # this changes the order so that swaylock first checks yubikey, then password then the fingerprint reader
        swaylock.rules.auth.fprintd.order =
          config.security.pam.services.swaylock.rules.auth.unix.order + 50;
    
        # never allow logins with yubikeys through ssh
        sshd.u2f.enable = false;
        sshd.fprintAuth = false;
    
        # password at login is needed to unlock gnome-keyring
        login.u2f.enable = false; 
        login.fprintAuth = false;

        polkit-1.u2f.enable = false;
      };
    };
  };
}
