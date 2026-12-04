{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.sylveon.programs.obsidian;
in
{

  options.sylveon.programs.obsidian.enable = mkEnableOption "Enable note database 'obsidian'";

  config = mkIf cfg.enable {
    sylveon.packages = {
      inherit (pkgs) obsidian;
    };
  };
}
