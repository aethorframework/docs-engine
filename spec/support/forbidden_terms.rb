# frozen_string_literal: true

# Scans the public files of the repository for terms that must not appear in them.
#
# The built-in list is generic. A git-ignored +.forbidden_terms+ file in the repository
# root may add one case-insensitive regexp per line (+#+ starts a comment).
class ForbiddenTerms
  # Files that are not text (the compressed bundles): reading them line by line proves nothing.
  BINARY_EXTENSIONS = %w[.gz .br .woff2].freeze
  # What the gem ships.
  PACKAGE_TREES = %w[lib app config assets].freeze

  # One forbidden term found at +path:line+.
  Hit = Data.define(:path, :line, :pattern) do
    class << self
      # @param path [String]
      # @param numbered_line [Array(String, Integer)] text and line number
      # @param patterns [Array<Regexp>]
      # @return [Array<Hit>]
      def scan(path, numbered_line, patterns)
        text, line = numbered_line
        clean = text.scrub
        patterns.select { |pattern| clean.match?(pattern) }.map { |pattern| new(path:, line:, pattern:) }
      end
    end

    def to_s = "#{path}:#{line}: #{pattern.source}"
  end

  # Built-in patterns.
  module Patterns
    COMMON = [
      /aethor-pro/i,
      /opentofu/i,
      /\baws\b/i,
      /\biac\b/i,
      /ProAdapters/i,
      /environment.?compute/i,
      /remote[_ ](configuration|target|resolution|inventory|runtime|apply|plan|profile)/i,
      %r{configurations/remote}i,
      %r{\.aethor/remote}i,
      /Remote(Target|Inventory|Resolution|Configuration)/,
    ].freeze
    # Not checked in {Scope::DOCUMENTS}.
    BARE_WORD = /\bpro\b/i
    # The engine names its viewers, but no Aethor tool that uses it. Checked in {PACKAGE_TREES} only.
    NEUTRAL = [/aethorify/i, /traefik/i, /Aethor::/].freeze
  end

  # Which files are scanned.
  module Scope
    # Glob patterns, relative to the repository root.
    DOCUMENTS = %w[README.md CHANGELOG.md CONTRIBUTING.md AGENTS.md docs/**/*.md].freeze
    TRACKED_TREES = %w[spec .github].freeze
    # The gate itself has to spell the terms it looks for.
    GATE_FILES = %w[spec/support/forbidden_terms.rb spec/package/forbidden_terms_spec.rb].freeze
    # Legal files and bundled third-party code may name other products; they are not scanned.
    LEGAL_FILES = %w[
      CLA.md
      CODE_OF_CONDUCT.md
      THIRD_PARTY_LICENSES.md
      assets/rapidoc/rapidoc-min.js
      assets/rapidoc/rapidoc-min.js.LICENSE.txt
      assets/scalar/standalone.js
      assets/scalar/standalone.js.LICENSE.txt
      LICENSE.txt
      NOTICE
      TRADEMARKS.md
    ].freeze
    EXTRA_FILE = ".forbidden_terms"

    class << self
      # @param path [String] repository-relative path
      # @return [Boolean] whether +path+ is a {DOCUMENTS} file
      def document?(path)
        DOCUMENTS.any? { |pattern| File.fnmatch?(pattern, path, File::FNM_PATHNAME) }
      end

      # @param path [String] repository-relative path
      # @return [Array<Regexp>] the patterns that depend on where +path+ is: the neutral ones in what the gem
      #   ships, the bare word everywhere but in the documentation
      def patterns_for(path)
        neutral = PACKAGE_TREES.any? { |tree| path.start_with?("#{tree}/") } ? Patterns::NEUTRAL : []
        document?(path) ? neutral : neutral + [Patterns::BARE_WORD]
      end
    end
  end

  # @param root [String] repository root
  def initialize(root)
    @root = root
  end

  # @return [Array<Hit>]
  def hits
    files.flat_map { |path| hits_in(path) }
  end

  # @return [Array<String>] repository-relative paths that are scanned
  def files
    candidates = package_files + ["aethor-docs-engine.gemspec"] + tracked_files + document_files
    (candidates - Scope::GATE_FILES - Scope::LEGAL_FILES)
      .uniq
      .select { |path| File.file?(File.join(@root, path)) }
      .sort
  end

  # @return [Array<Regexp>] patterns from the optional extra file
  def extra_patterns
    path = File.join(@root, Scope::EXTRA_FILE)
    return [] unless File.file?(path)

    File
      .readlines(path, chomp: true)
      .map { |line| line.sub(/#.*/, "").strip }
      .reject(&:empty?).map { |text| Regexp.new(text, Regexp::IGNORECASE) }
  end

  # @param path [String]
  # @return [Array<Regexp>] patterns that apply to +path+
  def patterns_for(path)
    Patterns::COMMON + extra_patterns + Scope.patterns_for(path)
  end

  private

  def document_files
    Scope::DOCUMENTS.flat_map { |pattern| Dir.glob(pattern, base: @root) }
  end

  def hits_in(path)
    patterns = patterns_for(path)
    File
      .foreach(File.join(@root, path))
      .with_index(1)
      .flat_map { |text, line| Hit.scan(path, [text, line], patterns) }
  end

  def package_files
    PACKAGE_TREES.flat_map { |tree| Dir.glob("#{tree}/**/*", base: @root) }.select do |path|
      File.file?(File.join(@root, path)) && !BINARY_EXTENSIONS.include?(File.extname(path))
    end
  end

  def tracked_files
    Scope::TRACKED_TREES.flat_map { |tree| Dir.glob("#{tree}/**/*", base: @root) }
  end
end
