## [Unreleased]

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
