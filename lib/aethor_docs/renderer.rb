# frozen_string_literal: true

require "action_view"

module AethorDocs
  # Renders the page's view with Action View alone, for the static export: the same template the engine's controller
  # renders, with no app and no request.
  module Renderer
    VIEWS = File.expand_path("../../app/views", __dir__)
    TEMPLATE = "aethor_docs/pages/show"

    module_function

    # @param page [Page]
    # @param viewer [Class<Viewers::Viewer>]
    # @return [String] the HTML of the page
    def html(page, viewer)
      lookup = ActionView::LookupContext.new([VIEWS])
      view = ActionView::Base.with_empty_template_cache.new(lookup, {}, nil)
      view.render(template: TEMPLATE, locals: { page:, viewer: })
    end
  end
end
