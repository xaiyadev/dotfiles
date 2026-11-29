# small helpers to keep the pages short
lib:
let
  link = url: inner: ''<a href="${url}" target="_blank" rel="noreferrer">${inner}</a>'';
in
{
  # custom-api widget
  api = attrs: { type = "custom-api"; } // attrs;

  # html template from ./templates
  tpl = name: builtins.readFile (./templates + "/${name}.html");

  # monitor site
  site = title: url: icon: { inherit title url icon; };

  # row of big numbers, `value` is a go template expression, `url` (optional) makes the number clickable
  # shows the http status instead of zeros when the request fails (e.g. wrong api key)
  statRow =
    stats:
    ''
      <style>.stat-link:hover .size-h3 { color: var(--color-primary); }</style>
      {{ if ne .Response.StatusCode 200 }}<p class="color-negative">{{ .Response.Status }}</p>{{ else }}<div class="flex justify-between text-center">''
    + lib.concatMapStrings (
      s:
      let
        inner = ''<div class="color-highlight size-h3">{{ ${s.value} }}</div><div class="size-h6">${s.label}</div>'';
      in
      if s ? url then ''<div class="stat-link">${link s.url inner}</div>'' else "<div>${inner}</div>"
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
