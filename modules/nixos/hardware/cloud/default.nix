{
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf mkOption;
  inherit (lib.types) nullOr enum;

  inherit (config.sylveon.hardware) cloud;
in
{
  imports = [
    ./upcloud.nix
  ];

  options.sylveon.hardware.cloud = mkOption {
    type = nullOr (enum [ "upcloud" ]);
    default = null;
    example = "upcloud";
    description = ''
      Which cloud provider this system is hosted at
    '';
  };

  # default cloud services options
  config = mkIf (cloud != null) {
    zramSwap.enable = true;

    boot = {
      loader.grub.useOSProber = false;

      initrd = {
        availableKernelModules = [
          "virtio_net"
          "virtio_pci"
          "virtio_mmio"
          "virtio_blk"
          "virtio_scsi"
          "9p"
          "9pnet_virtio"
          "virtiofs"
        ];

        kernelModules = [
          "virtio_balloon"
          "virtio_console"
          "virtio_rng"
          "virtio_gpu"
        ];
      };
    };
  };
}
