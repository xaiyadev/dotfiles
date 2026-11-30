# services running on apricot, only reachable inside the tailnet
w:
let
  immich = "https://photos.xaiya.dev";
  paperless = "https://paperless.xaiya.dev";
in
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
            (w.site "Immich" immich "si:immich")
            (w.site "Firefly III" "https://firefly.xaiya.dev" "si:fireflyiii")
            (w.site "Paperless" paperless "si:paperlessngx")
            (w.site "KitchenOwl" "https://kitchen.xaiya.dev" "mdi:silverware-fork-knife")
          ];
        }
        # things that are used through other apps
        {
          type = "monitor";
          title = "Services";
          sites = [
            (w.site "Files" "https://files.xaiya.dev" "mdi:folder-network" // { alt-status-codes = [ 207 ]; }) # webdav answers its root with a listing
            (w.site "Radicale" "https://dav.xaiya.dev" "mdi:calendar-account")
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

        (w.api {
          title = "Immich";
          title-url = immich;
          cache = "1h";

          url = "${immich}/api/server/statistics";
          headers.x-api-key = "\${IMMICH_API_KEY}";

          # storage bar, needs the `server.storage` permission on the api key
          subrequests.storage = {
            url = "${immich}/api/server/storage";
            headers.x-api-key = "\${IMMICH_API_KEY}";
          };

          template =
            w.statRow [
              {
                label = "PHOTOS";
                value = ''.JSON.Int "photos" | formatNumber'';
                url = "${immich}/photos";
              }
              {
                label = "VIDEOS";
                value = ''.JSON.Int "videos" | formatNumber'';
                url = "${immich}/search?query=%7B%22type%22%3A%22VIDEO%22%7D";
              }
              {
                label = "USAGE (GB)";
                value = ''div (.JSON.Int "usage" | toFloat) 1073741824 | toInt | formatNumber'';
                url = "${immich}/admin/server-status";
              }
            ]
            + w.tpl "immich-storage";
        })
        (w.api {
          title = "Paperless";
          title-url = paperless;
          cache = "5m";

          url = "${paperless}/api/statistics/";
          headers.Authorization = "Token \${PAPERLESS_KEY}";

          template = w.statRow [
            {
              label = "DOCUMENTS";
              value = ''.JSON.Int "documents_total" | formatNumber'';
              url = "${paperless}/documents";
            }
            {
              label = "INBOX";
              value = ''.JSON.Int "documents_inbox" | formatNumber'';
              # filter by the inbox tag, plain document list when no inbox tag exists
              url = ''${paperless}/documents{{ if .JSON.Exists "inbox_tags.0" }}?tags__id__all={{ .JSON.Int "inbox_tags.0" }}{{ end }}'';
            }
            {
              label = "TAGS";
              value = ''.JSON.Int "tag_count" | formatNumber'';
              url = "${paperless}/tags";
            }
          ];
        })
      ];
    }
  ];
}
