# frozen_string_literal: true

# Requests to the dummy app, where the engine is mounted at /docs.
module DummyApp
  include Rack::Test::Methods

  def app
    @app ||= Rails.application
  end
end
