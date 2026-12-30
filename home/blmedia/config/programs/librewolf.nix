{
  # add work password maanger extension
  programs.librewolf.policies.ExtensionSettings."firefox-enpass@enpass.io" = {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/firefox-enpass@enpass.io/latest.xpi";
  };
}
