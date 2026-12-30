{
  self,
  lib,
  config,
  ...
}:
let
  inherit (lib) any attrValues mkIf;
  inherit (self.lib.modules) mkSecret;

  isUsed = any (user: user.sylveon.programs.multi-scrobbler.enable) (
    attrValues config.home-manager.users
  );
in
{
  config = mkIf isUsed {
    age.secrets.multi-scrobbler-env = mkSecret {
      file = "multi-scrobbler-env";
      group = "users";
      mode = "440";
    };
  };
}
