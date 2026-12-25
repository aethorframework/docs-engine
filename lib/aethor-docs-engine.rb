# frozen_string_literal: true

# The file Bundler requires for `gem "aethor-docs-engine"` in an app's Gemfile: the engine is `AethorDocs`
# (aethor_docs.rb), so the app's routes can mount it with nothing else.
require_relative "aethor_docs"
