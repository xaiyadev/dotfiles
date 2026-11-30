# small helpers to keep the pages short
lib: {
  # custom-api widget
  api = attrs: { type = "custom-api"; } // attrs;

  # html template from ./templates
  tpl = name: builtins.readFile (./templates + "/${name}.html");

  # monitor site
  site = title: url: icon: { inherit title url icon; };

  # monitor site without a page to open: not clickable and greyed out, only the status is shown
  # ./assets/style.css finds these by the end of their url
  status = title: url: icon: {
    inherit title icon;
    url = "${url}#status";
  };

  # row of big clickable numbers, `value` is a go template expression
  # shows the http status instead of zeros when the request fails (e.g. wrong api key)
  statRow =
    stats:
    ''
      <style>.stat-link:hover .size-h3 { color: var(--color-primary); }</style>
      {{ if ne .Response.StatusCode 200 }}<p class="color-negative">{{ .Response.Status }}</p>{{ else }}<div class="flex justify-between text-center">''
    + lib.concatMapStrings (
      s:
      ''<div class="stat-link"><a href="${s.url}" target="_blank" rel="noreferrer"><div class="color-highlight size-h3">{{ ${s.value} }}</div><div class="size-h6">${s.label}</div></a></div>''
    ) stats
    + "</div>{{ end }}";

  # public records from the own pds
  pdsRecords = collection: limit: {
    url = "https://pds.xaiya.dev/xrpc/com.atproto.repo.listRecords";
    parameters = {
      repo = "xaiya.dev";
      inherit collection limit;
    };
  };
}
