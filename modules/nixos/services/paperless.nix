{
  lib,
  config,
  self,
  ...
}:
let
  inherit (self.lib.modules)
    mkService
    mkSecret
    ;
  inherit (lib)
    mkIf
    ;

  cfg = config.sylveon.services.paperless;
  kanidm = config.sylveon.services.kanidm;
in
{

  options.sylveon.services.paperless = mkService config "paperless" {
    port = 28981;
    proxy.websockets = true;
  };

  config = mkIf cfg.enable {
    age.secrets = {
      # env settings for paperless that need to be hidden
      paperless-env = mkSecret {
        file = "paperless-oidc.env";
        owner = config.services.paperless.user;

        generator = {
          dependencies = [ config.age.secrets.kanidm-oauth2-paperless ];
          script =
            { lib, decrypt, deps, ... }:
            ''
              # get the secret by the listed dependencies (our key)
              secret=$(${decrypt} ${(lib.head deps).file})

              # generate the JSON that is needed for paperless SOCIALACCOUNT_PROVIDORS
              json=${lib.escapeShellArg (builtins.toJSON {
                openid_connect = {
                  OAUTH_PKCE_ENABLED = true;

                  APPS = [
                    {
                      provider_id = "kanidm";
                      name = "Kanidm";
                      client_id = "paperless";
                      secret = "@secret@";
                      settings.server_url = "https://${kanidm.domain}/oauth2/openid/paperless";
                    }
                  ];
                };
              })}

              # put the generated variables into the file
              echo "PAPERLESS_SOCIALACCOUNT_PROVIDERS='"''${json//@secret@/$secret}"'"
            '';
        };
      };
    };

    sylveon.services.postgres.databases = [ "paperless" ];

    services = {
      paperless = {
        enable = true;
        inherit (cfg) port dataDir domain;

        address = cfg.host;

        configureTika = true;

        environmentFile = config.age.secrets.paperless-env.path;

        settings = {
          PAPERLESS_APPS = "allauth.socialaccount.providers.openid_connect";
          PAPERLESS_SOCIALACCOUNT_AUTO_SIGNUP = true;
          PAPERLESS_DISABLE_REGULAR_LOGIN = true;
          PAPERLESS_REDIRECT_LOGIN_TO_SSO = true;

          PAPERLESS_DBENGINE = "postgresql";
          PAPERLESS_DBHOST = "/run/postgresql";
          PAPERLESS_DBNAME = "paperless";
          PAPERLESS_DBUSER = "paperless";
        };
      };
    };

    # only wait for scheduler because the other services depend on it
    systemd.services.paperless-scheduler = {
      requires = [ "postgresql.target" ];
      after = [ "postgresql.target" ];
    };
  };
}
