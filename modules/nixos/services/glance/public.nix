# services running on apple (vps), reachable from the internet
w:
let
  pds = "https://pds.xaiya.dev";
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
            (w.site "Shared calendar" "https://share.xaiya.dev/dav/public" "mdi:calendar-export")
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
