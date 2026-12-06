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
      - [port]: The port used by the service
      - [host]: The address the service listens on, only itself if left empty
      - [description]: Teh description of the module, just the name if left empty
      - [dataDir]: Where the data of the service is going to be stored
      - [extraConfig]: if the config needs extra options

    # Type

    ```
    mkService :: String -> AttrSet -> AttrSet
    ```
  */
  mkService = 
    name: 
    {
      port,
      host ? "127.0.0.1",
      description ? name,

      # this assumes that you have an external drive mounted on '/mnt/storage'
      dataDir ? "/mnt/storage/services/${name}",

      # changes to the generated proxy settings
      proxy ? {},

      extraConfig ? {}
    }:
    {
      enable = lib.mkEnableOption description;

      domain = lib.mkOption { type = lib.types.str; default = "${name}.xaiya.dev"; };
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
