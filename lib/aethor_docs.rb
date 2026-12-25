# frozen_string_literal: true

require_relative "aethor_docs/version"
require_relative "aethor_docs/errors"
require_relative "aethor_docs/configuration"
require_relative "aethor_docs/content_security_policy"
require_relative "aethor_docs/asset_server"
require_relative "aethor_docs/export"
require_relative "aethor_docs/engine"

# The API reference of an app or a workspace, as a mountable Rails engine: one page drawn by a viewer (Scalar or
# RapiDoc) with the Aethor brand, from the documents a source gives.
#
#   # config/routes.rb
#   mount AethorDocs::Engine, at: "/docs"
#
#   # config/initializers/aethor_docs.rb
#   AethorDocs.configure do |config|
#     config.viewer = :rapidoc
#     config.source = AethorDocs::Sources::Files.new(glob: "swagger/v*/swagger.yaml")
#   end
#
#   # without an app: index.html and assets/
#   AethorDocs.export(directory: "public/docs", title: "Orders API", documents: [{ version: "v1", url: "v1.json" }])
module AethorDocs
  # Holds the configuration (avoids module instance variables).
  class State
    # @return [Configuration]
    attr_reader :config

    def initialize
      reset
    end

    # @return [Configuration]
    def reset
      @config = Configuration.new
    end
  end
  private_constant :State

  STATE = State.new
  private_constant :STATE

  class << self
    # @return [Configuration]
    def config = STATE.config

    # @yieldparam config [Configuration]
    # @return [Configuration]
    def configure
      yield(config)
      config
    end

    # Back to the defaults (for specs, and for a host that configures twice).
    # @return [Configuration]
    def reset_config = STATE.reset

    # @see Export.call
    def export(**) = Export.call(**)
  end
end
