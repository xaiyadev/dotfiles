{
  osConfig,
  lib,
  ...
}:
let
  inherit (lib)
    mkIf
    ;

  inherit (osConfig.sylveon.graphical) sway;
in
{
  config = mkIf sway.enable {
    programs.vicinae = {
      enable = true;

      systemd.enable = false; # Is started through sway
       

      enableFirefoxIntegration = false;
      enableLibrewolfIntegration = false;

      settings = {
        tray.enabled = false;

        close_on_focus_loss = false;
        pop_to_root_on_close = true;

        escape_key_behavior = "navigate_back";
        search_files_in_root = true;

        launcher_window = {
          opacity = 0.95;
          layer_shell.keyboard_interactivity = "exclusive";
        };

        font.normal = {
          family = "Maple Mono";
          size = 9.5;
        };

        theme.dark = {
          name = "catppuccin-mocha";
          icon_theme = "Catppuccin Mocha Flamingo";
        };
      };
    };
  };
}
