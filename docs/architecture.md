# Architecture

```text
lib/aethor_docs.rb                 AethorDocs.configure, .config, .export
lib/aethor_docs/
├── engine.rb                      AethorDocs::Engine (isolate_namespace)
├── configuration.rb               viewer, source, title, access; builds the Page
├── page.rb                        Page: title, documents (newest first), try_it, servers, asset_base
├── viewers.rb                     Viewers::Viewer (the port) and BUILT_IN
├── viewers/scalar.rb              Scalar's configuration from a Page
├── viewers/rapidoc.rb             RapiDoc's attributes from a Page, the palettes from the design system
├── sources/files.rb               the documents an app keeps as files
├── access/environment.rb          who may read the page, by Rails.env
├── asset_server.rb                serves assets/<version>/ (brotli, gzip, a year of cache)
├── content_security_policy.rb     the page's policy
├── renderer.rb                    Action View alone, for the export
└── export.rb                      index.html and assets/ in a directory
app/controllers/aethor_docs/pages_controller.rb   the page, and the documents a source gives
app/views/aethor_docs/pages/show.html.erb          the page: brand, viewer partial, scripts
app/views/aethor_docs/viewers/_<viewer>.html.erb   what each viewer needs in the body
config/routes.rb                   /, /openapi/:version.json, /assets/<version>/
assets/<viewer>/                   the vendored bundle (+ .gz, .br), its licence notices, aethor.css and aethor.js
dev/compress.rb, bin/compress      the compressed copies
spec/dummy/                        the host app of the specs
```

## The request

`GET <mount>/` runs the access policy, asks the configuration for a `Page` (the source's versions and URLs, its
title, Try it and servers; the asset base is `<mount>/assets/<version>`), sets the CSP and renders
`aethor_docs/pages/show` with the viewer's partial. The page links the brand's files (`aethor/css/brand.css`,
`aethor/js/brand.js`) and the viewer's (`<viewer>/aethor.css`, its bundle, `<viewer>/aethor.js`); the viewer's skin
calls `AethorBrand.mark()` and `AethorBrand.credit()` and puts them where the viewer has room.

`GET <mount>/assets/<version>/<dir>/<file>` is the `AssetServer`: `aethor/` is the design system's tree, every other
directory a viewer's. It sends the `.br` or `.gz` copy when the client accepts it and one exists.

## The export

`AethorDocs.export` builds the same `Page` with the asset base `assets`, renders the same view with Action View
alone (`Renderer`), and copies the viewer's directory and the design system's tree into `assets/`.

## Adding a viewer

A subclass of `Viewers::Viewer` with `id`, `version`, `bundle` (and `bundle_type` for an ES module), its directory
under `assets/` with the bundle, its notices, `aethor.css` and `aethor.js`, a partial in `app/views/aethor_docs/viewers/`,
an entry in `Viewers::BUILT_IN`, its pinned hash, `THIRD_PARTY_LICENSES.md`, and `bin/compress`.
