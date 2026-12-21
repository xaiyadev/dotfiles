# services running on apple (vps), reachable from the internet
w:
let
  pds = w.url "pds";
  kanidm = w.url "kanidm";
in
{
  name = "Public";

  columns = [
    {
      size = "small";
      widgets = [
        {
          type = "server-stats";
          servers = [
            {
              type = "remote";
              name = "apple";

              # glance agent on apple, see ./agent.nix
              url = w.url "glance-agent";
            }
          ];
        }
        {
          type = "rss";
          title = "News";
          cache = "1h";
          limit = 15;
          collapse-after = 5;
          feeds = [
            {
              #  TODO: add more, standalone rss feed manager?
              title = "isabel";
              url = "https://isabelroses.com/feed.xml";
            }
          ];
        }
      ];
    }
    {
      size = "full";
      widgets = [
        {
          type = "monitor";
          title = "Web pages";
          sites = [
            (w.site "Immich" (w.url "immich") "si:immich")
            (w.site "Paperless" (w.url "paperless") "si:paperlessngx")
            (w.site "KitchenOwl" (w.url "kitchenowl") "mdi:silverware-fork-knife")
            (w.site "Wakatime" (w.url "wakatime") "si:wakatime")
            (w.site "openNutrition" (w.url "opennutrition") "mdi:food-apple")
            (w.site "Yamtrack" (w.url "yamtrack") "mdi:playlist-check")
            (w.site "Glance" (w.url "glance") "mdi:view-dashboard")
          ];
        }
        {
          type = "monitor";
          title = "Services";
          sites = [
            (w.site "PDS" pds "si:bluesky" // { check-url = "${pds}/xrpc/_health"; })
            (w.site "Kanidm" kanidm "mdi:account-key" // { check-url = "${kanidm}/status"; })
            (w.planned "Mail" "mdi:email")
          ];
        }
      ];
    }
    {
      size = "small";
      widgets = [
        (w.api (
          {
            title = "Now playing";
            cache = "1m";
            template = w.tpl "now-playing";
          }
          // w.pdsRecords "fm.teal.actor.status" 1
        ))
        (w.api (
          {
            title = "Recent scrobbles";
            cache = "5m";
            template = w.tpl "scrobbles";
          }
          // w.pdsRecords "fm.teal.feed.play" 10
        ))
      ];
    }
  ];
}
