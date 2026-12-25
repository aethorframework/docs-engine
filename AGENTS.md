# Agent context for aethor-docs-engine

A mountable Rails engine for the API reference page of an app or a workspace: a viewer (Scalar or RapiDoc) with the
Aethor brand from `aethor-design-system`, documents from a source, and a static export. This file is the index; the
detail is in `docs/`.

## Commands

```bash
bundle exec rspec                 # the dummy app in spec/dummy mounts the engine at /docs
bundle exec rubocop
bundle exec reek .                # with a path: without one it reads stdin and checks nothing
gem build aethor-docs-engine.gemspec
bin/compress                      # the .gz and .br copies of the viewer bundles (--check: report only)
bin/bump patch                    # X.Y.Z|patch|minor|major: version, changelog, lockfile
```

## What to read, and when

| Before you... | Read |
|---|---|
| Touch anything | [`docs/architecture.md`](docs/architecture.md) |
| Contribute | [`CONTRIBUTING.md`](CONTRIBUTING.md) |

## Rules that decide what is a bug

- Nothing is loaded from another host: no CDN, no telemetry, no font a viewer fetches by itself. The page's
  `Content-Security-Policy` enforces it; a viewer that needs more is configured, not let through.
- The vendored bundles are the published builds, byte for byte (a spec pins their hashes), with their licences
  beside them and in `THIRD_PARTY_LICENSES.md`. After vendoring a new one, run `bin/compress`.
- The engine names its viewers but no Aethor tool that uses it: `spec/package/forbidden_terms_spec.rb`.
- The brand's markup and styles come from `aethor-design-system` (`brand.js`, `brand.css`); a viewer's skin only
  places them and maps the palette onto the viewer.
- RuboCop and Reek stay at their strict defaults. Never relax a cop or add a suppression comment.
- Agents do not `git add`, commit or push. Before the first release there are no feature branches: work on `main`.
