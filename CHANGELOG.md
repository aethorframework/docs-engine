## [Unreleased]

## [0.2.0] - 2026-12-28

### Added

- `config.viewer` and `config.source` take a Proc or Method that receives the request and answers the viewer's id or
  a source. A host that serves the documents of several workspaces from one mount (a console) picks each
  workspace's source, and its viewer, from the request, with no state shared between requests. A viewer or a source
  given as a plain value works as before; a callable that answers something that is not a viewer or a source is
  refused with the same errors.

## [0.1.1] - 2026-12-25

### Fixed

- `gem "aethor-docs-engine"` in an app's Gemfile loads the engine. Bundler requires a gem by its name, and the gem had
  only `aethor_docs.rb`, so Bundler loaded nothing and the app failed with `uninitialized constant AethorDocs` at its
  initializer or its routes, unless it required `aethor_docs` itself. `lib/aethor-docs-engine.rb` requires it.
- The page answers in an app with ActiveRecord. The controller kept the engine's configuration under `config`, the
  name of the controller's own, which ActiveRecord's controller runtime reads for the logger on every render, so the
  page failed with `undefined method 'logger' for an instance of AethorDocs::Configuration`.

## [0.1.0] - 2026-12-25

### Added

- `AethorDocs::Engine`, a mountable Rails engine: the API reference page at the mount, its assets under
  `assets/<version>/` (cached for a year, the viewer bundles sent with brotli or gzip), and the documents of a
  source that gives them at `openapi/<version>.json`.
- Two viewers, vendored unmodified: Scalar API Reference 1.88.0 (default) and RapiDoc 9.3.8, each with a skin that
  places the Aethor brand from `aethor-design-system` (the floating mark and the page's name, "Powered by Aethor")
  and a version selector when there are several versions. Nothing is loaded from another host: no telemetry, no
  fonts from a CDN, and a `Content-Security-Policy` that allows only the page's origin and the documents' servers.
- `AethorDocs::Sources::Files`: the documents an app keeps as files (rswag's `swagger/v*/swagger.yaml` by default),
  served elsewhere (`/api-docs`); the title from `AETHOR_SERVICE_DISPLAY_NAME` or the newest document.
- `AethorDocs::Access::Environment`: anyone in development and test, HTTP basic in staging, nobody in production.
- `AethorDocs.export`: the same page as static files, for a host without an app.
- `bin/compress`: the `.gz` and `.br` copies of the viewer bundles, and `--check`.
