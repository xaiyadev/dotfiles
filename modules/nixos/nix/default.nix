{
  imports = [
    ./comin # deployments

    ./nix.nix # nix environment configuration
    ./nixpkgs.nix # packages configuration
    ./substituters.nix # Caches etc.
  ];
}
