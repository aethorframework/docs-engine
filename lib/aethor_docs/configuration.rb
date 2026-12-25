# frozen_string_literal: true

require_relative "access/environment"
require_relative "errors"
require_relative "page"
require_relative "sources/files"
require_relative "viewers"

module AethorDocs
  # What a host app sets in `config/initializers/aethor_docs.rb` (`AethorDocs.configure`): the viewer, where the
  # documents come from, the title when the source's is not wanted, and who may read the page.
  class Configuration
    # What every source answers (see {Sources::Files}).
    SOURCE = %i[versions title try_it? servers url document].freeze

    attr_reader :viewer, :source, :access, :title

    def initialize
      @viewer = :scalar
      @source = Sources::Files.new
      @access = Access::Environment.new
      @title = nil
    end

    # @param id [Symbol, String] a viewer of {Viewers}
    # @raise [ConfigurationError] when it is not one
    def viewer=(id)
      Viewers.fetch(id)
      @viewer = id.to_sym
    end

    # @param source [Object] answers every method of {SOURCE}
    # @raise [ConfigurationError] when it lacks one
    def source=(source)
      SOURCE.each { |name| source.public_method(name) }
      @source = source
    rescue NameError => error
      raise ConfigurationError, "a source answers #{SOURCE.join(", ")}; this one lacks #{error.name}"
    end

    # @param policy [#call] called with the controller before the page is shown
    # @raise [ConfigurationError] when it is not callable
    def access=(policy)
      policy.public_method(:call)
      @access = policy
    rescue NameError
      raise ConfigurationError, "an access policy answers call(controller)"
    end

    # @param title [String, nil] the page's title; nil for the source's
    def title=(title)
      @title = title
    end

    # @return [Class<Viewers::Viewer>]
    def viewer_class = Viewers.fetch(viewer)

    # @param asset_base [String] where the assets are, from the page
    # @param document_url [#call] the URL of a version's document the engine serves itself
    # @return [Page]
    def page(asset_base:, document_url:)
      documents = source.versions.map do |version|
        Page::Document.new(version:, url: source.url(version) || document_url.call(version))
      end
      Page.new(
        title: title || source.title,
        documents:,
        try_it: source.try_it?,
        servers: source.servers,
        asset_base:,
      )
    end
  end
end
