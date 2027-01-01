{
  imports = [
    ./fileSystem.nix
  ];

  networking.hostName = "apricot";

  sylveon = {
    profiles.server.enable = true;

    users = [ "xaiya" ];
    hardware.cpu = "intel";

    # internal server
    networking.tailscale.isServer = true;

    services = {
      postgres.enable = true;

      # -- services
      immich = {
        enable = true;
        proxy.enable = true;
      };

      paperless = {
        enable = true;
        proxy.enable = true; 
      };

      kitchenowl = {
        enable = true;
        proxy.enable = true;
      };

      wakatime = {
        enable = true;
        proxy.enable = true;
      };

      healthlog = {
        enable = true;
        proxy.enable = true;
      };

      glance = {
        enable = true;
        proxy.enable = true;
      };

      yamtrack = {
        enable = true;
        proxy.enable = true;
      };

      firefly.enable = true;
      home-assistant.enable = true;
      droposs.enable = true;
      harmonia.enable = true;

      webdav.enable = true;
      radicale.enable = true;

    };
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
