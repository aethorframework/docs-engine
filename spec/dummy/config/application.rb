# frozen_string_literal: true

require "action_controller/railtie"
require "aethor_docs"

# The host app of the specs.
module Dummy
  # The smallest host app: the engine mounted at /docs, the documents of swagger/ as an rswag app has them.
  class Application < Rails::Application
    config.root = File.expand_path("..", __dir__)
    config.load_defaults(Rails::VERSION::STRING.to_f)
    config.eager_load = false
    config.secret_key_base = "dummy" * 16
    config.logger = Logger.new(nil)
    config.hosts.clear

    routes.append do
      mount AethorDocs::Engine, at: "/docs"
    end
  end
end

Dummy::Application.initialize!
