{ lib, ... }:
let
  inherit (lib) mkForce;
in
{

  imports = [
    ./networkmanager.nix
    ./davfs.nix
    ./openssh.nix
    ./tailscale.nix
    ./systemd.nix
  ];

  networking = {
    # networkd configures the cloud host
    # NetworkManager handles the other fluff
    useDHCP = mkForce false;
    useNetworkd = mkForce true;

    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
    ];
  };
}
