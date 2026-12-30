{
  imports = [
    ./sway.nix # Window Manager Sway
    ./loginManager.nix # Login manager (greetd)
    ./multi-scrobbler.nix # loads the secret for the scrobbler (the service itself is home-manager)
    ./extraPackages.nix # Extra Pacakges that are installed
  ];
}
