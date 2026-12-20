# services running on apricot
w:
{
  name = "Private";

  columns = [
    {
      size = "small";
      widgets = [
        {
          type = "server-stats";
          servers = [
            {
              type = "local";
              name = "apricot";
              mountpoints."/mnt/storage".name = "storage";
            }
          ];
        }
        {
          type = "calendar";
          first-day-of-week = "monday";
        }
      ];
    }
    {
      size = "full";
      widgets = [
        # things that are opened in the browser
        {
          type = "monitor";
          title = "Web pages";
          sites = [
            (w.site "Firefly III" (w.url "firefly") "si:fireflyiii")
            (w.site "Home Assistant" (w.url "home-assistant") "si:homeassistant")
            (w.site "Drop" (w.url "droposs") "mdi:gamepad-variant")
          ];
        }
        # things that are used through other apps
        {
          type = "monitor";
          title = "Services";
          sites = [
            (w.site "Files" (w.url "webdav") "mdi:folder-network" // { alt-status-codes = [ 207 ]; }) # webdav answers its root with a listing
            (w.site "Radicale" (w.url "radicale") "mdi:calendar-account")
          ];
        }
      ];
    }
    {
      size = "small";
      widgets = [
        # community widget: https://github.com/glanceapp/community-widgets/tree/main/widgets/tailscale-devices
        (w.api {
          title = "Tailscale Devices";
          title-url = "https://login.tailscale.com/admin/machines";
          cache = "10m";

          url = "https://api.tailscale.com/api/v2/tailnet/-/devices";
          headers.Authorization = "Bearer \${TAILSCALE_API_KEY}";

          template = w.tpl "tailscale-devices";
        })
      ];
    }
  ];
}
