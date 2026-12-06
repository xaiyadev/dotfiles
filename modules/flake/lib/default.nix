{
  lib,
  self,
  ...
}:
{
  # reachable as self.lib in every module
  flake.lib = lib.fixedPoints.makeExtensible (final: {
    modules = import ./modules.nix { inherit lib self; };
  });
}
