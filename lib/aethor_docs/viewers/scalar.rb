# frozen_string_literal: true

module AethorDocs
  module Viewers
    # The Scalar API reference, offline: the page loads nothing from another host, sends no telemetry and offers no
    # developer tools, no agent, no client button and no proxy.
    class Scalar < Viewer
      # Scalar's own settings: the Aethor theme (`aethor.css`) and nothing that calls home.
      OPTIONS = {
        theme: "none",
        telemetry: false,
        showDeveloperTools: "never",
        hideClientButton: true,
        proxyUrl: "",
        agent: { disabled: true },
      }.freeze

      class << self
        def id = :scalar

        def version = "1.88.0"

        def bundle = "standalone.js"

        # @param page [Page]
        # @return [Hash] the configuration of Scalar: the document to open or, with several versions, one source per
        #   version (the newest is the default) for its selector
        def configuration(page)
          OPTIONS.merge(page.try_it ? {} : { hideTestRequestButton: true }).merge(documents(page))
        end

        private

        def documents(page)
          default = page.default
          return { url: default.url } if page.single?

          { sources: page.documents.map { |document| source(document, default) } }
        end

        def source(document, default)
          version = document.version
          {
            title: version,
            slug: version,
            url: document.url,
            default: document == default,
          }
        end
      end
    end
  end
end
