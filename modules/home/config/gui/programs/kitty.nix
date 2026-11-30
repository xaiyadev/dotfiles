{
  config,
  osConfig,
  lib,
  ...
}:
let
  inherit (lib) mkIf;

  inherit (osConfig.sylveon.graphical) sway;
in
{
  config = mkIf sway.enable {
    programs.kitty = {
      enable = true;

      shellIntegration.enableZshIntegration = config.programs.zsh.enable;
      enableGitIntegration = true;

      settings = {
        # removing annoying things
        enable_audio_bell = false;

        # slightly see-through so the wallpaper shows
        background_opacity = 0.98;
      };
    };
  };
}
