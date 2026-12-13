{
  imports = [
    ./fileSystem.nix
  ];

  networking.hostName = "apple";

  sylveon = {
    profiles.server.enable = true;

    users = [ "xaiya" ];
    hardware.cloud = "upcloud";

    services = {
      nginx.enable = true;
      postgres.enable = true;
      kanidm.enable = true;
      glance-agent.enable = true;

      pds = {
        enable = true;
        proxy.enable = true;
      };
    };
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
