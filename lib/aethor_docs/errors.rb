# frozen_string_literal: true

module AethorDocs
  # A setting of the engine that cannot be used: an unknown viewer, a source that answers neither URLs nor
  # documents, an access policy that is not callable.
  class ConfigurationError < StandardError; end
end
