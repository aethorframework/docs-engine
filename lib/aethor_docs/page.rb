# frozen_string_literal: true

require "uri"

module AethorDocs
  # What one API reference page shows, whatever viewer draws it and wherever it is served.
  #
  # +documents+ are newest first; the first is the one a viewer opens. +asset_base+ is where the viewer's files and
  # the brand's are: under the mount for a served page, `assets` (relative) for an exported one.
  class Page < Data.define(:title, :documents, :try_it, :servers, :asset_base)
    # One API version and the URL of its OpenAPI document.
    Document = Data.define(:version, :url)

    # The origin of a URL (`https://api.example.com`, with the port only when it is not the scheme's).
    module Origin
      module_function

      # @param url [String]
      # @return [String, nil] nil for what is not an absolute http or https URL
      def of(url)
        uri = URI.parse(url)
        return unless uri.is_a?(URI::HTTP)

        port = uri.port
        "#{uri.scheme}://#{uri.host}#{":#{port}" unless port == uri.default_port}"
      rescue URI::InvalidURIError
        nil
      end
    end

    # The page of a source.
    #
    # @param source [Object] answers every method of {Configuration::SOURCE}
    # @param asset_base [String]
    # @param document_url [#call] the URL of a version's document the engine serves itself
    # @return [Page]
    class << self
      def of(source, asset_base:, document_url:)
        documents = source.versions.map do |version|
          Document.new(version:, url: source.url(version) || document_url.call(version))
        end
        new(title: source.title, documents:, try_it: source.try_it?, servers: source.servers, asset_base:)
      end
    end

    # @return [Boolean] whether there is one version, so nothing to choose
    def single?
      documents.one?
    end

    # @return [Document]
    def default
      documents.first
    end

    # @param path [String] a file of the asset tree (`scalar/standalone.js`, `aethor/css/brand.css`)
    # @return [String] its URL from the page
    def asset(path)
      "#{asset_base}/#{path}"
    end

    # @return [Array<String>] the origins the page may send requests to besides its own: those of the documents'
    #   servers when Try it is on
    def connect_origins
      try_it ? servers.filter_map { |url| Origin.of(url) }.uniq : []
    end
  end
end
