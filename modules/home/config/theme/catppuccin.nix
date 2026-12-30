{
  osConfig,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  imports = [ inputs.catppuccin.homeModules.catppuccin ];

  # Use the global catppuccin configuration
  config = mkIf osConfig.catppuccin.enable {
    catppuccin = {
      enable = true;
      autoEnable = true;

      inherit (osConfig.catppuccin)
        accent
        flavor
        ;
    };
  };
}
