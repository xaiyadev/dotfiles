{ ... }:
{

  imports = [
    ./config
  ];

  sylveon = {
    programs = {
      librewolf.enable = true;
      obsidian.enable = true;

      music-players = [ "tidal" ];
    };
  };
}
