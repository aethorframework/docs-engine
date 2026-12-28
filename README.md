# aethor-docs-engine

A mountable Rails engine for the API reference page of an app or a workspace: [Scalar](https://scalar.com/) or
[RapiDoc](https://rapidocweb.com/) draws the OpenAPI documents with the Aethor brand (from
[`aethor-design-system`](https://github.com/aethorframework/design-system)), one version or several with a
selector, and nothing is loaded from another host. A static export writes the same page as files for hosts without
an app.

## Install

```ruby
# Gemfile
gem "aethor-docs-engine"
```

```ruby
# config/routes.rb
mount AethorDocs::Engine, at: "/docs"
```

With nothing else, the page reads the documents rswag writes (`swagger/v1/swagger.yaml`, `swagger/v2/...`), points
the viewer at their URLs under `/api-docs` (rswag-api), and draws them with Scalar.

## Configure

```ruby
# config/initializers/aethor_docs.rb
AethorDocs.configure do |config|
  config.viewer = :rapidoc                     # :scalar (default) or :rapidoc
  config.source = AethorDocs::Sources::Files.new(
    glob: "swagger/v*/swagger.yaml",           # one document per version, the version as a v<n> directory
    url: "/api-docs/%<version>s/swagger.yaml", # where something else serves each one
  )
  config.title = "Orders API"                  # default: AETHOR_SERVICE_DISPLAY_NAME, else the newest info.title
  config.access = ->(controller) { controller.head(:not_found) unless controller.request.local? }
end
```

| Setting | Default | What it does |
|---|---|---|
| `viewer` | `:scalar` | The viewer that draws the page |
| `source` | `Sources::Files.new` | Where the documents come from (below) |
| `title` | the source's | The page's title and the name beside the mark |
| `access` | `Access::Environment.new` | Who may read the page: anyone in development and test; HTTP basic in staging with `DOCS_BASIC_AUTH_USER` and `DOCS_BASIC_AUTH_PASSWORD` (a 404 without them); a 404 in production. Any object that answers `call(controller)` |

`viewer` and `source` may also be a Proc or a Method that takes the request and answers the viewer's id or a source,
for a host that serves several sets of documents from one mount:

```ruby
config.source = ->(request) { workspaces.find(request.host).source }
config.viewer = ->(request) { workspaces.find(request.host).viewer }
```

A source answers `versions` (newest first), `title`, `try_it?`, `servers`, `url(version)` and `document(version)`.
When `url` is nil the engine serves `document(version)` itself at `<mount>/openapi/<version>.json`; that is how a
source that builds its documents in memory plugs in.

## The page

- The newest version opens; with several, the viewer shows a selector.
- The page sends a `Content-Security-Policy` that allows only its own origin, and the documents' servers for Try
  it.
- The assets are under `<mount>/assets/<version>/`, cached for a year; the viewer bundles are sent with brotli or
  gzip to a browser that accepts them (Scalar's goes from 4.8 MB to 1.1 MB).
- To change the page, put a view at the same path in the app: `app/views/aethor_docs/pages/show.html.erb`.

## Export

```ruby
AethorDocs.export(
  directory: "public/docs",
  title: "Orders API",
  viewer: :scalar,
  documents: [{ version: "v2", url: "openapi/v2.json" }, { version: "v1", url: "openapi/v1.json" }],
  try_it: false,
)
```

It writes `index.html` and `assets/` with relative URLs; the documents are the caller's to write where the URLs
point.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions need the [CLA](CLA.md).

## License

Apache License 2.0 ([LICENSE.txt](LICENSE.txt)). The bundled viewers keep their MIT licences
([THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)); the Aethor names and logo are covered by
[TRADEMARKS.md](TRADEMARKS.md).
