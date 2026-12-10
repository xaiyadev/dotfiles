{
  lib,
  config,
  ...
}:
let
  inherit (lib) 
    mkIf 
    mkOption 
    mapAttrs
    ;

  inherit (lib.types) 
    attrsOf 
    str
    ;

  cfg = config.sylveon.networking.davfs;
in
{
  options.sylveon.networking.davfs.mounts = mkOption {
    type = attrsOf str;
    default = { };
    description = "WebDAV urls to mount; name = their mount point";
  };

  config = mkIf (cfg.mounts != { }) {
    services.davfs2 = {
      enable = true;

      settings.globalSection = {
        use_locks = false;
        gui_optimize = true;

        # my webdav instances are running through my tailnet, dont need auth
        ask_auth = false;
      };
    };

    fileSystems = mapAttrs (_: device: {
      inherit device;
      fsType = "davfs";

      options = [
        # network directory
        "_netdev"

        # cant boot into if tailscale not available
        # so we mount it after opening it the first time instead
        "noauto" 
        "x-systemd.automount"

        # timeouts
        "x-systemd.idle-timeout=5m"
        "x-systemd.mount-timeout=15s"

        # permissions
        "gid=users"
        "dir_mode=0770"
        "file_mode=0660"
      ];
    }) cfg.mounts;
  };
}
