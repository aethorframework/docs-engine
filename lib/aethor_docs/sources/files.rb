# frozen_string_literal: true

require "yaml"

module AethorDocs
  module Sources
    # The OpenAPI documents an app keeps as files, one per API version (`swagger/v1/swagger.yaml`, what rswag
    # writes), served by something else at +url+ (rswag-api at `/api-docs`). The engine reads them for the title and
    # the servers, and gives the page their URLs.
    #
    # A source answers `versions` (newest first), `title`, `try_it?`, `servers`, `url(version)` (nil when the engine
    # serves the document) and `document(version)` (nil when it is served elsewhere); this one gives URLs.
    class Files
      GLOB = "swagger/v*/swagger.yaml"
      URL = "/api-docs/%<version>s/swagger.yaml"
      # The version an app starts with, before its first document is generated.
      FIRST = "v1"
      UNTITLED = "API docs"
      # The name an Aethor workspace gives the service, when it runs in one.
      DISPLAY_NAME = "AETHOR_SERVICE_DISPLAY_NAME"

      # One document of the glob, read when asked.
      class Document < Data.define(:path)
        VERSION = %r{/(v\d+)/[^/]+\z}

        # @return [String, nil] the version in its path (`v2`)
        def version = path[VERSION, 1]

        # @return [Integer] the version's number, for the order
        def number = version.delete_prefix("v").to_i

        # @return [String, nil] its title without its version ("orders API V2" is "orders API" when its
        #   `info.version` is v2), or nil when it has none
        def title
          title, version = section("info").values_at("title", "version")
          stripped = title.to_s.sub(/\s+#{Regexp.escape(version.to_s)}\z/i, "").strip
          stripped unless stripped.empty?
        end

        # @return [Array<String>] the URLs of its servers
        def servers
          Array(content["servers"]).filter_map { |server| server["url"] if server.is_a?(Hash) }
        end

        private

        def section(name)
          value = content[name]
          value.is_a?(Hash) ? value : {}
        end

        def content
          document = YAML.safe_load_file(path)
          document.is_a?(Hash) ? document : {}
        rescue Psych::Exception, SystemCallError
          {}
        end
      end

      # @param glob [String] the documents, relative to +root+, with the version as a `v<n>` directory
      # @param url [String] the URL of a version's document (`%<version>s`)
      # @param root [Proc, String] the app's root, or a block that gives it (`Rails.root` by default)
      # @param env [#fetch] where the workspace's name for the service is (`ENV` by default)
      def initialize(glob: GLOB, url: URL, root: -> { Rails.root }, env: ENV)
        @glob = glob
        @url = url
        @root = root.is_a?(Proc) ? root : -> { root }
        @env = env
      end

      # @return [Array<String>] the versions that have a document, newest first; `["v1"]` while none has one
      def versions
        documents.empty? ? [FIRST] : newest_first.map(&:version)
      end

      # @param version [String]
      # @return [String]
      def url(version)
        format(@url, version:)
      end

      # @return [nil] the documents are served elsewhere
      def document(_version) = nil

      # @return [String] the name the workspace gives the service, else the title of the newest document, else
      #   "API docs"
      def title
        display_name || newest_first.first&.title || UNTITLED
      end

      # @return [Boolean] the app's own documents can always be tried against the app
      def try_it? = true

      # @return [Array<String>] the URLs of the servers the documents declare
      def servers
        documents.flat_map(&:servers).uniq
      end

      private

      def documents
        Dir
          .glob(File.join(@root.call.to_s, @glob))
          .map { |path| Document.new(path:) }
          .select(&:version)
      end

      def newest_first
        documents.sort_by { |document| -document.number }
      end

      def display_name
        @env.fetch(DISPLAY_NAME, "").strip.then { |name| name unless name.empty? }
      end
    end
  end
end
