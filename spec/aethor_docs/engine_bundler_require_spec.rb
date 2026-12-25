# frozen_string_literal: true

require "open3"
require "rbconfig"

# An app's Gemfile names the gem, and Bundler.require requires its name: that alone must load the engine.
RSpec.describe AethorDocs::Engine do
  let(:lib) { File.expand_path("../../lib", __dir__) }

  it "loads when an app's Bundler requires the gem by its name" do
    script = 'require "aethor-docs-engine"; print AethorDocs::Engine.name'
    out, status = Open3.capture2e(RbConfig.ruby, "-rbundler/setup", "-I", lib, "-e", script)
    expect([out, status.success?]).to eq(["AethorDocs::Engine", true])
  end
end
