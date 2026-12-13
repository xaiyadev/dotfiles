{ 
  lib, 
  self,
  ... 
}:
let
  /** 
    Creates the option for a service

    # Arguments

    - [name]: The name of the service
    - [config]: the modules current config
      - [port]: The port used by the service
      - [host]: The address the service listens on, only itself if left empty
      - [description]: Teh description of the module, just the name if left empty
      - [domain]: The address the service is reached at, "<name>.xaiya.dev" if left empty
      - [dataDir]: Where the data of the service is going to be stored
      - [extraConfig]: if the config needs extra options

    # Type

    ```
    mkService :: String -> AttrSet -> AttrSet
    ```
  */
  mkService = 
    config: # needed because if we try to load it from this file it would take the flake config not the nixos modules config
    name: 
    {
      port,
      description ? name,
      domain ? "${name}.xaiya.dev",

      # if nginx runs on the machine the 'localhost' range is enough
      # other devices need to reach it if no nginx is there (through tailscale for example)
      # so we give it 0.0.0.0 instead
      host ? 
        if config.sylveon.services.nginx.enable 
        then "127.0.0.1" 
        else "0.0.0.0"
      ,

      # this assumes that you have an external drive mounted on '/mnt/storage'
      dataDir ? "/mnt/storage/services/${name}",

      # changes to the generated proxy settings
      proxy ? {},

      extraConfig ? {}
    }:
    {
      enable = lib.mkEnableOption description;

      domain = lib.mkOption { type = lib.types.str; default = domain; };
      host = lib.mkOption { type = lib.types.str; default = host; };
      port = lib.mkOption { type = lib.types.port; default = port; };
      dataDir = lib.mkOption { type = lib.types.path; default = dataDir; };

      # proxy settings returning given data from mkService or using the default
      proxy = {
        enable = lib.mkOption { type = lib.types.bool; default = proxy.enable or false; }; 
        websockets = lib.mkOption { type = lib.types.bool; default = proxy.websockets or false; };
        extraConfig = lib.mkOption { type = lib.types.lines; default = proxy.extraConfig or ""; };
      };

    } // extraConfig;

    /**
      Create secrets
    */
    mkSecret =
      {
        file,
        ...
      }@args:
      let
        args' = removeAttrs args [ "file" ];
      in
      {
        rekeyFile = "${self}/secrets/${file}.age";
      } // args';
in
{
  inherit 
    mkService
    mkSecret
    ;
}
