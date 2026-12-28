# frozen_string_literal: true

module AethorDocs
  # The API reference page, and the documents of a source that gives them itself. `ActionController::Base`, not the
  # app's `ApplicationController`, so it works in an API-only app and takes none of the app's filters.
  class PagesController < ActionController::Base
    TEMPLATE = "aethor_docs/pages/show"
    private_constant :TEMPLATE

    before_action :check_access

    def show
      page = docs_config.page(
        asset_base: "#{request.script_name}/assets/#{VERSION}",
        document_url: method(:document_path),
        request:,
      )
      response.headers["Content-Security-Policy"] = ContentSecurityPolicy.for(page)

      render(TEMPLATE, layout: false, locals: { page:, viewer: docs_config.viewer_class(request) })
    end

    def document
      source = docs_config.source_for(request)
      version = params[:version]
      content = source.document(version) if source.versions.include?(version)

      content ? render(json: content) : head(:not_found)
    end

    private

    def check_access
      docs_config.access.call(self)
    end

    def document_path(version)
      "#{request.script_name}/openapi/#{version}.json"
    end

    # The engine's configuration, read once per request. Not `config`: that is the controller's own, which Rails
    # reads for its logger.
    def docs_config
      @docs_config ||= AethorDocs.config
    end
  end
end
