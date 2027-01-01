{
  config,
  lib,
  pkgs,
  ...
}:
let

  inherit (lib)
    genAttrs
    mkEnableOption
    mkIf
    ;

  cfg = config.sylveon.programs.librewolf;
in
{

  options.sylveon.programs.librewolf.enable = mkEnableOption "enable web-browser based on firefox";

  config = mkIf cfg.enable {
    programs.librewolf = {
      enable = true;

      # needed for keepass to work with librewolf
      nativeMessagingHosts = [ pkgs.keepassxc ];

      settings = {
        "browser.fullscreen.autohide" = false;

        "browser.sessionstore.resume_from_crash" = false;

        "webgl.disabled" = false;
        "browser.translations.enable" = false;

        # Enable fingerprint but not for these specific overrides (mostly style and clock)
        "privacy.resistFingerprinting" = false;
        "privacy.fingerprintingProtection" = true;
        "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme,-JSDateTimeUTC";

        "media.ffmpeg.vaapi.enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;

        "extensions.abuseReport.enabled" = false;
        "browser.contentblocking.report.lockwise.enabled" = false;

        "identity.fxaccounts.enabled" = false;
        "identity.fxaccounts.toolbar.enabled" = false;
        "identity.fxaccounts.pairing.enabled" = false;
        "identity.fxaccounts.commands.enabled" = false;
      };

      policies = {
        # disable annoying tools
        DisplayBookmarksToolbar = "never";
        DisableFirefoxAccounts = true;
        DisableFeedbackCommands = true;
        
        # Clear history
        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
          History = true;

          Exceptions = [
            "https://xaiya.dev"
            "http://apricot"
              
            "https://google.com"
            "https://youtube.com"
            "https://github.com"

            "https://witchsky.app"
            "https://teal.fm"
            "https://tangled.org"

            "https://discord.com"
            "https://proton.me"

            "https://tailscale.com"
          ];
        };

        # Allow our self-hosted http pages
        HttpAllowlist = [
          "http://apricot:8050" # Firefly
          "http://apricot:8080" # Drop
          "http://apricot:8123" # Home Assistant
        ];

        # Install extensions
        ExtensionSettings =
          genAttrs
            [
              "uBlock0@raymondhill.net"
              "sponsorBlocker@ajay.app"
              "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" # Return YouTube Dislike

              "FirefoxColor@mozilla.com"
              "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}" # Stylus

              "keepassxc-browser@keepassxc.org"
            ]
            (ext: {
              installation_mode = "force_installed";
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/${ext}/latest.xpi";
            }) // { "*".installation_mode = "blocked"; };

        # Configure extensions (global)
        "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite.filterLists = [
          "user-filters"
          
          # LibreWolf defaults
          "ublock-filters"
          "ublock-badware"
          "ublock-privacy"
          "ublock-unbreak"
          "ublock-quick-fixes"
          "easylist"
          "easyprivacy"
          "adguard-spyware-url"
          "urlhaus-1"
          "curben-phishing"
          "plowe-0"
          "LegitimateURLShortener"
          
          # Germany
          "DEU-0"
          
          # cookie notices
          "fanboy-cookiemonster"
          "ublock-cookies-easylist"
        ];
      };

      profiles.default = {
        extensions = {
          force = true; # Needed for catppuccin
          
          # if using Stylus:
          # stylus themes need to be manually imported from now
          # please create and import a new style file from here: https://catppuccin-userstyles-customizer.uncenter.dev/
        };


        search = {
          force = true;

          default = "DuckDuckGo";
          privateDefault = "DuckDuckGo";

          engines = 
          let
            mkEngine = name: alias: template: icon: {
              inherit name;
              inherit icon; 

              urls = [ { inherit template; } ];
              definedAliases = [ alias ];
            };
          in
          {
            # nixos searches
            NixEE = mkEngine 
              "NixEE" "@n" 
              "https://search.nix.ee/?query={searchTerms}" 
              "https://search.nix.ee/favicon.ico";

            Noogle = mkEngine
              "Noogle" "@no"
              "https://noogle.dev/q/?term={searchTerms}"
              "https://noogle.dev/favicon.ico";

            # search engines
            Kagi = mkEngine
              "Kagi" "@k"
              "https://kagi.com/search?q={searchTerms}"
              "https://kagi.com/favicon-32x32.png";

          DuckDuckGo = mkEngine
            "DuckDuckGo" "@d"
            "https://noai.duckduckgo.com/?q={searchTerms}"
            "https://noai.duckduckgo.com/favicon.ico";
          };
        };
      };
    };
  };
}
