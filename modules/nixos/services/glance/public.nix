# services running on apple (vps), reachable from the internet
w:
let
  pds = "https://pds.xaiya.dev";
  share = "https://share.xaiya.dev";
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
              url = "http://100.123.111.113:27973";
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
          title = "Services";
          sites = [
            (w.site "PDS" pds "si:bluesky" // { check-url = "${pds}/xrpc/_health"; })
          ];
        }

        # everything that is published through the share module, see systems/apple
        # the titles end with the path on share.xaiya.dev a share of that kind is reachable under
        {
          type = "monitor";
          title = "Shared · share.xaiya.dev";
          sites = [
            (w.site "Calendar · /dav/public" "${share}/dav/public" "mdi:calendar-export")

            # a click opens the place where the shares are managed, the check asks the public address
            (w.site "Photos · /photos" "https://photos.xaiya.dev/shared-links" "si:immich" // { check-url = "${share}/photos/healthcheck"; })
            (w.site "Recipes · /kitchen" "https://kitchen.xaiya.dev" "mdi:silverware-fork-knife" // { check-url = "${share}/kitchen/api/health/8M4F88S8ooi4sMbLBfkkV7ctWwgibW6V"; })
            (w.site "Documents · /paperless" "https://paperless.xaiya.dev/documents" "si:paperlessngx" // { check-url = "${share}/paperless/"; alt-status-codes = [ 302 404 ]; })

            (w.status "Files · /files" "${share}/files/" "mdi:folder-network" // { alt-status-codes = [ 404 ]; })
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
