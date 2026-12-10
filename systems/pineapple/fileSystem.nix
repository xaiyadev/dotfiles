{ config, ... }:
{
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/277aad2a-b128-4c54-8351-2c18c94b9f5d";
    fsType = "btrfs";
    options = [ "subvol=@" ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/7DD9-50F7";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/6355637c-d51c-4718-9133-ad301068e561"; }
  ];


  sylveon.networking.davfs.mounts."/mnt/webdav/apricot" =
    "http://apricot:${toString config.sylveon.services.webdav.port}/";
}
