# frozen_string_literal: true

require "rails"
require "action_controller/railtie"

module AethorDocs
  # The mountable engine: `mount AethorDocs::Engine, at: "/docs"` in the host app's routes serves the page at the
  # mount, its assets under `assets/<version>/` and, for a source that gives the documents themselves,
  # `openapi/<version>.json`.
  class Engine < ::Rails::Engine
    isolate_namespace AethorDocs
  end
end
