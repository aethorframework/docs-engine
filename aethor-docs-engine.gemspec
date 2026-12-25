# frozen_string_literal: true

require_relative "lib/aethor_docs/version"

Gem::Specification.new do |spec|
  spec.name = "aethor-docs-engine"
  spec.version = AethorDocs::VERSION
  spec.authors = ["Aethor Framework"]
  spec.email = ["dev@aethorframework.org"]

  spec.summary = "Rails engine for the API reference of an app or a workspace."
  spec.description = <<~DESC.tr("\n", " ").strip
    A mountable Rails engine that serves the OpenAPI documents of an app or a workspace with the Aethor brand.
  DESC
  spec.homepage = "https://aethorframework.org/"
  spec.license = "Apache-2.0"
  spec.required_ruby_version = ">= 4.0"

  # What ships: the code, the engine's app and routes, the viewers, and the documents Apache-2.0 and the viewers'
  # licences ask to distribute.
  spec.files = Dir["lib/**/*", "app/**/*", "config/**/*", "assets/**/*"] +
    %w[CHANGELOG.md LICENSE.txt NOTICE README.md THIRD_PARTY_LICENSES.md TRADEMARKS.md]
  spec.require_paths = ["lib"]

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/aethorframework/docs-engine"
  spec.metadata["changelog_uri"] = "https://github.com/aethorframework/docs-engine/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/aethorframework/docs-engine/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Runtime dependencies: the Rails parts an engine needs, and the brand.
  spec.add_dependency "actionpack", ">= 7.1", "< 9"
  spec.add_dependency "actionview", ">= 7.1", "< 9"
  spec.add_dependency "aethor-design-system", "~> 0.2"
  spec.add_dependency "railties", ">= 7.1", "< 9"
end
