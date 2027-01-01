{ pkgs, ... }:
{
  sylveon.packages = { inherit (pkgs) devenv; };
}
