{ ... }:
{

  imports = [
    ./config
    ./extraPackages.nix
  ];

  sylveon = {
    programs = {
      librewolf.enable = true;
      discord.enable = true;

      obsidian.enable = true;

      keepassxc.enable = true;

      music-players = [ "tidal" ];
    };
  };
}
