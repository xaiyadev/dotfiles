{ config, ... }: {
  # swap out sudo with sudo-rs just like ubunut does
  # <https://discourse.ubuntu.com/t/adopting-sudo-rs-by-default-in-ubuntu-25-10/60583>
  security.sudo-rs = {
    enable = true;

    # if the device has no possiblity for a yubikey (like a server)
    # we just allow it password-less
    wheelNeedsPassword = config.sylveon.hardware.yubikey.enable;

    # only allow members of the wheel group to execute sudo
    execWheelOnly = true;

    # remove lectures
    extraConfig = ''
      Defaults !lecture
      Defaults timestamp_timeout=0
      Defaults env_keep += "EDITOR PATH DISPLAY"
    '';
  };
}
