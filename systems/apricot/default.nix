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
      # -- services
      immich = {
        enable = true;
        host = "0.0.0.0";

        proxy.enable = true;
      };

      paperless = {
        enable = true;
        host = "0.0.0.0";

        proxy.enable = true; 
      };


      #kitchenowl.enable = true;
      #webdav.enable = true;
      #radicale.enable = true;
      #glance.enable = true;
      #
      #firefly.enable = true;
      #
      #gameCloud.enable = true;
    };
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
