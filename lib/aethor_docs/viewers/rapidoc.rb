# frozen_string_literal: true

require "aethor_design"
require "json"

module AethorDocs
  module Viewers
    # RapiDoc, a web component: the Aethor brand goes in its `nav-logo` slot with a version selector when there are
    # several versions, the credit in its `footer` slot, and its colors are the brand's (`aethor.js` switches them
    # with the system's light or dark mode).
    class Rapidoc < Viewer
      # The attributes of `<rapi-doc>` that do not depend on the page.
      ATTRIBUTES = {
        "render-style" => "read",
        "show-header" => "false",
        "allow-spec-url-load" => "false",
        "allow-spec-file-load" => "false",
        # RapiDoc loads Open Sans from Google Fonts unless told not to; the page uses Exo 2 from the brand.
        "load-fonts" => "false",
        "regular-font" => '"Exo 2", system-ui, sans-serif',
      }.freeze
      # RapiDoc's color attributes and the brand color of each, on a dark page and on a light one.
      DARK = {
        "bg-color" => "void",
        "nav-bg-color" => "night",
        "text-color" => "ice",
        "nav-text-color" => "fog",
        "primary-color" => "aether-light",
      }.freeze
      LIGHT = DARK.merge(
        "bg-color" => "ice",
        "nav-bg-color" => "ice",
        "text-color" => "void",
        "nav-text-color" => "slate",
        "primary-color" => "aether-deep",
      ).freeze

      class << self
        def id = :rapidoc

        def version = "9.3.8"

        def bundle = "rapidoc-min.js"

        def bundle_type = "module"

        # @param page [Page]
        # @return [Hash{String => String}] the attributes of `<rapi-doc>`: the dark palette on the page, the light one
        #   in `data-aethor-light` for `aethor.js`
        def attributes(page)
          try = page.try_it.to_s
          ATTRIBUTES
            .merge("spec-url" => page.default.url, "allow-try" => try, "allow-server-selection" => try)
            .merge(palette("dark", DARK))
            .merge("data-aethor-light" => JSON.generate(palette("light", LIGHT)))
        end

        private

        def palette(theme, names)
          { "theme" => theme }
            .merge(names.transform_values { |name| AethorDesign::Colors::VALUES.fetch(name) })
        end
      end
    end
  end
end
