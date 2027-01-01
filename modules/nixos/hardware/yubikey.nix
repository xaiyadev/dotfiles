{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) 
    mkEnableOption
    mkIf
    ;

  cfg = config.sylveon.hardware.yubikey;
in
{

  options.sylveon.hardware.yubikey.enable = mkEnableOption "yubikey";

  config = mkIf cfg.enable {
    hardware.gpgSmartcards.enable = true;

    services = {
      pcscd.enable = true;
      udev.packages = [ pkgs.yubikey-personalization ];
    };

    # Add yubico's official tools
    sylveon.packages = {
      inherit (pkgs) 
        yubikey-manager 
        yubioath-flutter
        ;
    };

    # let gpg share the yubikey with other apps
    environment.etc."gnupg/scdaemon.conf".text = "disable-ccid\n";
  };
}
