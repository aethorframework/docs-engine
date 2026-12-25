# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require "bundler/setup"
require "rspec"
require "rack/test"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

require_relative "dummy/config/application"

Dir[File.join(__dir__, "support", "**", "*.rb")].each { |support| require support }

RSpec.configure do |config|
  config.expect_with(:rspec) do |expectations|
    expectations.syntax = :expect
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with(:rspec) do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching(:focus)
  config.disable_monkey_patching!
  config.warnings = false
  config.default_formatter = "doc" if config.files_to_run.one?
  config.order = :random
  Kernel.srand(config.seed)

  config.define_derived_metadata do |metadata|
    metadata[:aggregate_failures] = true unless metadata.key?(:aggregate_failures)
  end

  config.after { AethorDocs.reset_config }
end
