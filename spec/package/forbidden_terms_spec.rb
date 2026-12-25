# frozen_string_literal: true

RSpec.describe ForbiddenTerms do
  subject(:scanner) { described_class.new(repository_root) }

  let(:repository_root) { File.expand_path("../..", __dir__) }

  it "finds no forbidden term" do
    expect(scanner.hits.map(&:to_s)).to eq([])
  end

  it "scans the package, gemspec and specs" do
    expect(scanner.files).to include("lib/aethor_docs.rb", "aethor-docs-engine.gemspec", "spec/spec_helper.rb")
  end

  context "with a compressed bundle in the package" do
    include TmpRoot

    let(:repository_root) { root }

    before do
      FileUtils.mkdir_p(File.join(root, "assets/scalar"))
      FileUtils.mkdir_p(File.join(root, "lib"))
      FileUtils.touch(File.join(root, "assets/scalar/standalone.js.br"))
      FileUtils.touch(File.join(root, "lib/aethor_docs.rb"))
    end

    it "does not read the binary files" do
      expect(scanner.files).to eq(["lib/aethor_docs.rb"])
    end
  end

  it "scans the skins, views and routes" do
    expect(scanner.files)
      .to include("assets/scalar/aethor.js", "app/views/aethor_docs/pages/show.html.erb", "config/routes.rb")
  end

  it "skips the vendored bundles" do
    expect(scanner.files).not_to include("assets/scalar/standalone.js", "assets/rapidoc/rapidoc-min.js.LICENSE.txt")
  end

  it "keeps the package from naming tools" do
    expect(scanner.patterns_for("lib/aethor_docs.rb")).to include(*described_class::Patterns::NEUTRAL)
  end

  it "lets the docs name tools" do
    expect(scanner.patterns_for("README.md")).not_to include(*described_class::Patterns::NEUTRAL)
  end

  it "does not scan the gate's own files" do
    expect(scanner.files).not_to include(*described_class::Scope::GATE_FILES)
  end

  it "scans the documentation files" do
    expect(scanner.files).to include("README.md", "CHANGELOG.md", "AGENTS.md", "docs/architecture.md")
  end

  it "allows the bare word in the docs" do
    expect(scanner.patterns_for("README.md")).not_to include(described_class::Patterns::BARE_WORD)
  end

  it "checks the bare word in other files" do
    expect(scanner.patterns_for("lib/aethor_docs.rb")).to include(described_class::Patterns::BARE_WORD)
  end
end
