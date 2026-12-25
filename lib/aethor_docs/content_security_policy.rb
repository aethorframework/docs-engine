# frozen_string_literal: true

module AethorDocs
  # The Content-Security-Policy of the page: everything from the page's own origin, the viewers' inline styles, and
  # Try it requests to the servers the documents declare. Nothing else is loaded or called.
  module ContentSecurityPolicy
    module_function

    # @param page [Page]
    # @return [String]
    def for(page)
      {
        "default-src" => ["'self'"],
        "script-src" => ["'self'"],
        "style-src" => %w['self' 'unsafe-inline'],
        "img-src" => %w['self' data:],
        "font-src" => %w['self' data:],
        "connect-src" => ["'self'", *page.connect_origins],
        "worker-src" => %w['self' blob:],
        "base-uri" => ["'self'"],
        "form-action" => ["'self'"],
        "frame-ancestors" => ["'self'"],
      }.map { |directive, sources| "#{directive} #{sources.join(" ")}" }
       .join("; ")
    end
  end
end
