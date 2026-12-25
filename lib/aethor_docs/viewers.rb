# frozen_string_literal: true

require_relative "errors"

module AethorDocs
  # The viewers that draw the page: each one a bundle vendored under `assets/<directory>/`, a skin that places the
  # Aethor brand in it, and the partial of its page. Chosen with `config.viewer`.
  module Viewers
    # Where the files of every viewer are.
    ROOT = File.expand_path("../../assets", __dir__)

    # Port for a viewer. A subclass names its files and turns a {Page} into what its partial needs.
    class Viewer
      class << self
        # @return [Symbol]
        def id = raise(NotImplementedError)

        # @return [String] the version of the vendored bundle
        def version = raise(NotImplementedError)

        # @return [String] its directory under `assets/`, and under the asset base of a page
        def directory = id.to_s

        # @return [String] the vendored bundle, served compressed when the client accepts it (`bin/compress`)
        def bundle = raise(NotImplementedError)

        # @return [Array<String>] stylesheets the page links after the brand's, relative to the asset base
        def stylesheets = ["#{directory}/aethor.css"]

        # @return [String, nil] the `type` of the bundle's script tag (`module` for an ES module)
        def bundle_type = nil

        # @return [Array<Hash>] the scripts the page loads after the brand's: `src` relative to the asset base and
        #   `type` (nil for a classic script)
        def scripts
          [
            { src: "#{directory}/#{bundle}", type: bundle_type },
            { src: "#{directory}/aethor.js", type: nil },
          ]
        end

        # @return [String] the partial that draws the viewer in the page
        def partial = "aethor_docs/viewers/#{id}"

        # @return [String] the absolute path of its files
        def path = File.join(ROOT, directory)

        # @return [String] the absolute path of its bundle
        def bundle_path = File.join(path, bundle)
      end
    end

    class << self
      # @param id [Symbol, String]
      # @return [Class<Viewer>]
      # @raise [ConfigurationError] for a viewer the engine does not have
      def fetch(id)
        BUILT_IN.fetch(id.to_sym) do
          raise ConfigurationError, "unknown viewer #{id.inspect}; one of #{ids.join(", ")}"
        end
      end

      # @return [Array<Symbol>]
      def ids = BUILT_IN.keys

      # @return [Array<Class<Viewer>>]
      def all = BUILT_IN.values
    end
  end
end

require_relative "viewers/scalar"
require_relative "viewers/rapidoc"

module AethorDocs
  module Viewers
    # The viewers the engine has, by id.
    BUILT_IN = { scalar: Scalar, rapidoc: Rapidoc }.freeze
  end
end
