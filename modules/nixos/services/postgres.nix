{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkForce
    mkOption
    mkEnableOption
    ;

  inherit (lib.types)
    listOf
    str
    ;

  cfg = config.sylveon.services.postgres;
in
{
  options.sylveon.services.postgres = {
    enable = mkEnableOption "postgres";

    databases = mkOption {
      type = listOf str;
      default = [ ];
      description = "Databases to create; string = username + service";
    };
  };

  config = mkIf cfg.enable {
    services.postgresql = {
      enable = true;
      package = pkgs.postgresql_16;

      # generate the databases based on our modules options
      ensureDatabases = cfg.databases;
      ensureUsers = map (name: {
        inherit name;
        ensureDBOwnership = true;
      }) cfg.databases;

      settings.listen_addresses = mkForce "";

      # allow login: user + databasename identical
      identMap = ''users /^(.*)$ \1'';

      authentication = mkForce ''
        local all postgres peer map=postgres
        local all all      peer map=users
      '';
    };
  };
}
