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

    # What the host gives to choose a viewer or a source for each request: a Proc or a Method. A source is an object,
    # so it is told apart from this.
    module PerRequest
      module_function

      # @param candidate [Object]
      # @return [Boolean]
      def callable?(candidate) = candidate.is_a?(Proc) || candidate.is_a?(Method)
    end

    attr_reader :viewer, :source, :access, :title

    def initialize
      @viewer = :scalar
      @source = Sources::Files.new
      @access = Access::Environment.new
      @title = nil
    end

    # @param id [Symbol, String, Proc] a viewer of {Viewers}, or a Proc or Method that takes the request and
    #   answers one
    # @raise [ConfigurationError] when it is neither
    def viewer=(id)
      if PerRequest.callable?(id)
        @viewer = id
      else
        Viewers.fetch(id)
        @viewer = id.to_sym
      end
    end

    # @param source [Object, #call] answers every method of {SOURCE}, or a Proc or Method that takes the request
    #   and answers such a source (one per workspace, for instance)
    # @raise [ConfigurationError] when it lacks one
    def source=(source)
      @source = PerRequest.callable?(source) ? source : checked_source(source)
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

    # @param request [#call, Object, nil] the request, for a viewer given as a callable
    # @return [Class<Viewers::Viewer>]
    def viewer_class(request = nil)
      id = PerRequest.callable?(viewer) ? viewer.call(request) : viewer
      Viewers.fetch(id)
    end

    # @param request [Object, nil] the request, for a source given as a callable
    # @return [Object] the source that answers for it
    # @raise [ConfigurationError] when a callable source answers something that is not a source
    def source_for(request = nil)
      return source unless PerRequest.callable?(source)

      checked_source(source.call(request))
    end

    # @param asset_base [String] where the assets are, from the page
    # @param document_url [#call] the URL of a version's document the engine serves itself
    # @param request [Object, nil] the request, for a source given as a callable
    # @return [Page]
    def page(asset_base:, document_url:, request: nil)
      page = Page.of(source_for(request), asset_base:, document_url:)
      title ? page.with(title:) : page
    end

    private

    def checked_source(candidate)
      SOURCE.each { |name| candidate.public_method(name) }
      candidate
    rescue NameError => error
      raise ConfigurationError, "a source answers #{SOURCE.join(", ")}; this one lacks #{error.name}"
    end
  end
end
