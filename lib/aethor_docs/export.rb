# frozen_string_literal: true

require "aethor_design"
require "fileutils"

require_relative "page"
require_relative "renderer"
require_relative "viewers"

module AethorDocs
  # The page as static files, for a host that serves a directory (a CI artifact, GitHub Pages, a local web server):
  # `index.html` and `assets/` (the viewer's files, with their compressed copies, and the brand's), every URL
  # relative. The documents are the caller's: it writes them where the URLs it gives point.
  module Export
    ASSETS = "assets"
    # What a page has when the caller does not say.
    DEFAULTS = { try_it: true, servers: [] }.freeze

    module_function

    # @param directory [String] where the page goes; created when missing
    # @param viewer [Symbol, String]
    # @param page [Hash] `title:`, `documents:` (`version:` and `url:` of each version, newest first), and
    #   optionally `try_it:` (true) and `servers:` (the documents' server URLs)
    # @return [Array<String>] the files written, relative to +directory+, sorted
    def call(directory:, viewer: :scalar, **page)
      viewer_class = Viewers.fetch(viewer)
      copy_assets(directory, viewer_class)
      File.write(File.join(directory, "index.html"), Renderer.html(page_of(page), viewer_class))
      written(directory)
    end

    def page_of(fields)
      documents = fields.fetch(:documents).map { |entry| document(entry) }
      Page.new(**DEFAULTS, **fields, documents:, asset_base: ASSETS)
    end

    def document(entry)
      entry.is_a?(Page::Document) ? entry : Page::Document.new(**entry.to_h.transform_keys(&:to_sym))
    end

    def copy_assets(directory, viewer)
      assets = File.join(directory, ASSETS)
      FileUtils.mkdir_p(assets)
      FileUtils.cp_r(viewer.path, File.join(assets, viewer.directory))
      AethorDesign.copy_to(File.join(assets, "aethor"))
    end

    def written(directory)
      files = Dir.glob("{index.html,#{ASSETS}/**/*}", base: directory)
      files.select { |file| File.file?(File.join(directory, file)) }.sort
    end
  end
end
