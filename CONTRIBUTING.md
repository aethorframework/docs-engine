# Contributing

```bash
bundle install
bundle exec rspec
bundle exec rubocop
bundle exec reek .               # with a path: without one it reads stdin and checks nothing
bin/compress --check             # needs the brotli command
```

The Ruby version is in `.ruby-version`. Pull requests must pass RSpec, RuboCop, Reek and the dependency audit, which
CI runs, and sign the [CLA](CLA.md) on the first one. RuboCop and Reek keep their default configuration: fix an
offense in the code, not in `.rubocop.yml` or `.reek.yml`.

To vendor a new build of a viewer: replace its bundle and licence notices under `assets/<viewer>/` with the
published files, update the version in `lib/aethor_docs/viewers/<viewer>.rb`, the pinned hash in
`spec/aethor_docs/viewers_spec.rb` and `THIRD_PARTY_LICENSES.md`, then run `bin/compress`.
