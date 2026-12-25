# frozen_string_literal: true

require "open3"
require "zlib"

require_relative "../lib/aethor_docs/viewers"

module Dev
  # Writes the `.gz` and `.br` copies of each viewer's bundle, which the asset server sends to a client that accepts
  # them. Both are reproducible: gzip with no name and no time, brotli at its highest quality. Run after vendoring a
  # new bundle; `--check` fails when a copy is missing or does not hold the bundle.
  class Compress
    # A copy that is missing or does not hold its bundle, or a codec that failed.
    class Error < StandardError; end

    # The two codecs, gzip in Ruby and brotli through its command.
    module Codec
      NO_TIME = "\0\0\0\0".b.freeze

      module_function

      # @param bytes [String]
      # @return [String] the gzip stream with its time (bytes 4 to 7 of the header) set to zero, so the same bytes
      #   give the same file
      def gzip(bytes)
        Zlib.gzip(bytes, level: Zlib::BEST_COMPRESSION).tap { |stream| stream[4, 4] = NO_TIME }
      end

      # @param command [Array<String>] the brotli command and its arguments
      # @return [String] its output
      # @raise [Error] when it fails
      def run(*command)
        output, status = Open3.capture2(*command, binmode: true)
        status.success? ? output : raise(Error, "failed: #{command.join(" ")}")
      end
    end

    # The copies each bundle has.
    EXTENSIONS = %w[.gz .br].freeze

    # @param viewers [Array<Class<AethorDocs::Viewers::Viewer>>]
    # @param brotli [String] the brotli command
    def initialize(viewers: AethorDocs::Viewers.all, brotli: "brotli")
      @viewers = viewers
      @brotli = brotli
    end

    # @return [Array<String>] the bundles, absolute
    def bundles = @viewers.map(&:bundle_path)

    # @return [Array<String>] the copies written
    def write
      bundles.flat_map do |bundle|
        File.binwrite("#{bundle}.gz", Codec.gzip(File.binread(bundle)))
        Codec.run(@brotli, "--best", "--force", "--keep", "--output=#{bundle}.br", bundle)
        %W[#{bundle}.gz #{bundle}.br]
      end
    end

    # @return [Array<String>] what is wrong, one line per copy; empty when every copy holds its bundle
    def problems
      bundles
        .product(EXTENSIONS)
        .filter_map { |bundle, extension| problem("#{bundle}#{extension}", bundle) }
    end

    private

    # @return [String, nil]
    def problem(copy, bundle)
      return "#{copy}: missing (run bin/compress)" unless File.file?(copy)

      unless inflate(copy) == File.binread(bundle)
        "#{copy}: does not hold #{File.basename(bundle)} (run bin/compress)"
      end
    end

    def inflate(copy)
      copy.end_with?(".gz") ? Zlib.gunzip(File.binread(copy)) : Codec.run(@brotli, "--decompress", "--stdout", copy)
    end
  end
end
