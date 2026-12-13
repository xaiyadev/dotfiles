{ lib, config }:
let
  services = config.sylveon.services;
in
rec {
  url =
    name:
    let
      inherit (services.${name}) domain;
    in
    "${if lib.hasInfix ":" domain then "http" else "https"}://${domain}";

  # custom-api widget
  api = attrs: { type = "custom-api"; } // attrs;

  # html template from ./templates
  tpl = name: builtins.readFile (./templates + "/${name}.html");

  # monitor site
  site = title: url: icon: { inherit title url icon; };

  planned = title: icon: {
    inherit title icon;
    url = "https://xaiya.dev#planned";
  };

  # public records from the own pds
  pdsRecords = collection: limit: {
    url = "${url "pds"}/xrpc/com.atproto.repo.listRecords";
    parameters = {
      repo = "xaiya.dev";
      inherit collection limit;
    };
  };
}
