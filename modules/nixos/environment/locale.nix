{ lib, ... }:
let
  inherit (lib) mkForce;
in
{
  console.keyMap = mkForce "de";

  time = {
    timeZone = "Europe/Berlin";
    hardwareClockInLocalTime = true;
  };

  i18n = {
    # Default language english
    defaultLocale = "en_US.UTF-8";

    # support english locale if needed
    extraLocales = [
      "en_GB.UTF-8/UTF-8"
    ];

    # Time/date german
    extraLocaleSettings.LC_TIME = "de_DE.UTF-8";
  };
}
