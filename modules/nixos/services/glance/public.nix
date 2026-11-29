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
