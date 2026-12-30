{
  lib,
  ...
}:
let
  inherit (lib) mkOption;
  inherit (lib.types) nullOr enum listOf;
in
{
  imports = [
    # -- clients
    ./tidal.nix
    ./youtube-music.nix

    # -- scrobbler
    ./multi-scrobbler.nix
  ];

  options.sylveon.programs.music-players = mkOption {
    type = nullOr (
      listOf (enum [
        "tidal"
        "youtube-music"
      ])
    );
    default = null;
    example = [ "tidal" ];
    description = ''
      Which music players the user should have installed.
    '';
  };
}
