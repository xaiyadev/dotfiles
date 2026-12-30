{
  imports = [
    ./fileSystem.nix
  ];

  sylveon = {

    profiles = {
      graphical.enable = true;
      laptop.enable = true;
      gaming.enable = true;
    };

    users = [
      "xaiya"
      "blmedia"
    ];

    hardware = {
      framework.enable = true;
      cpu = "amd";
      gpu = "amd";

      yubikey.enable = true;
    };

    # services.docker.enable = true;
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
