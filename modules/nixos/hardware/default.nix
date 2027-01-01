{
  imports = [
    ./networking # all things network related (vpn, wi-fi, etc.)
    ./cpu.nix
    ./gpu
    ./power.nix # power-management (for mostly system that have batteries (laptops))
    ./audio.nix # Audio settings and configuration (pipewire; alsa; etc.)
    ./bluetooth.nix

    ./controller.nix # controller setup
    ./yubikey.nix

    ./firmware.nix # updating firmware
    ./framework.nix # configuration for framework-specific tools (e.g fw-fanctrl)
    ./cloud
  ];
}
