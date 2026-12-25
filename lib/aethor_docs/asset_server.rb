# frozen_string_literal: true

require "aethor_design"
require "rack/files"
require "rack/mime"

require_relative "viewers"

module AethorDocs
  # Serves the page's files under `<mount>/assets/<version>/`: `aethor/...` from aethor-design-system and
  # `<viewer>/...` from the engine, whatever asset pipeline the host app has, or none. A file that has a `.br` or
  # `.gz` beside it (`bin/compress`) is sent that way to a client that accepts it. The path carries the engine's
  # version, so the files are cached for a year and a new release is a new URL.
  class AssetServer
    CACHE = "public, max-age=31536000, immutable"
    # Tried in this order against the client's `Accept-Encoding`.
    ENCODINGS = { "br" => ".br", "gzip" => ".gz" }.freeze

    # A file of the tree and the encoding it is sent in (nil: as it is).
    class Served < Data.define(:path, :encoding)
      class << self
        # @param path [String] the file asked for
        # @param accepted [String] the client's `Accept-Encoding`
        # @return [Served]
        def for(path, accepted)
          encoding = ENCODINGS.keys.find do |name|
            accepted.include?(name) && File.file?("#{path}#{ENCODINGS[name]}")
          end

          new(path:, encoding:)
        end
      end

      # @return [String] the file sent: the compressed copy, or the file itself
      def file = encoding ? "#{path}#{ENCODINGS.fetch(encoding)}" : path

      # @param env [Hash] the Rack environment
      # @return [Array(Integer, Hash, #each)] the response of Rack::Files for the file sent, with {#headers}
      def respond(env)
        sent = file
        request = env.merge("PATH_INFO" => "/#{File.basename(sent)}")
        status, headers, body = Rack::Files.new(File.dirname(sent)).call(request)
        [status, headers.merge(self.headers), body]
      end

      # @return [Hash{String => String}] the type of the file asked for, its cache and its encoding
      def headers
        {
          "content-type" => Rack::Mime.mime_type(File.extname(path)),
          "cache-control" => CACHE,
        }.merge("vary" => "accept-encoding")
         .merge(encoding ? { "content-encoding" => encoding } : {})
      end
    end

    class << self
      # @return [Hash{String => String}] each directory of the asset tree and where its files are
      def roots
        { "aethor" => AethorDesign::Assets::ROOT }
          .merge(Viewers.all.to_h { |viewer| [viewer.directory, viewer.path] })
      end

      # @return [Array(Integer, Hash, Array)]
      def not_found = [404, { "content-type" => "text/plain" }, ["Not Found"]]
    end

    # @param roots [Hash{String => String}]
    def initialize(roots = self.class.roots)
      @roots = roots
    end

    # @param env [Hash] the Rack environment
    # @return [Array(Integer, Hash, #each)]
    def call(env)
      path = file(env["PATH_INFO"].to_s)
      path ? Served.for(path, env["HTTP_ACCEPT_ENCODING"].to_s).respond(env) : self.class.not_found
    end

    private

    # @return [String, nil] the file the request names, when it is one of the tree
    def file(path_info)
      directory, name = path_info.delete_prefix("/").split("/", 2)
      root = @roots[directory]
      return unless root && name && !name.split("/").include?("..")

      path = File.join(root, name)
      path if File.file?(path)
    end
  end
end
