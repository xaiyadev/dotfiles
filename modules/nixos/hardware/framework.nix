{ 
  lib, 
  config, 
  ... 
}:
let
  inherit (lib) 
    mkIf 
    mkAfter
    mkEnableOption
    mkOption
    ;
  
  inherit (lib.types)
    str
    ;

  cfg = config.sylveon.hardware.framework;
in
{

  options.sylveon.hardware.framework = {
    enable = mkEnableOption "Enable framework device configuration";

    keyboardIdProduct = mkOption {
      type = str;
      default = "0018";
      description = ''
        The keyboard product id. Used to disable keyboard if lid is closed
        Default is just framework keyboard at the center
      '';
    };
  };
  
  config = mkIf cfg.enable {
    # fingrerpint scanner
    services.fprintd.enable = true;

    # setup fan control for framework devices
    hardware.fw-fanctrl = {
      enable = true;

      settings = {
        defaultStrategy = "almost-silent";

        strategies.almost-silent = {
          fanSpeedUpdateFrequency = 5;
          movingAverageInterval = 60;
          speedCurve = [
            { temp = 0;   speed = 22;  }
            { temp = 82;  speed = 22;  }   # programming / normal work: inaudible
            { temp = 86;  speed = 30;  }
            { temp = 90;  speed = 40;  }
            { temp = 94;  speed = 55;  }
            { temp = 97;  speed = 75;  }
            { temp = 100; speed = 100; }   # Tctl limit, APU throttles itself here
          ];
        };
      };
    };

    # Prevent wakeup from keyboard touch if lid is close
    services.udev.extraRules = mkAfter ''
      ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="32ac", ATTR{idProduct}=="${cfg.keyboardIdProduct}", ATTR{power/wakeup}="disabled"
    '';
  };

}
