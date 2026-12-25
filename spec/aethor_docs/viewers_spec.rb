# frozen_string_literal: true

require "digest"

RSpec.describe AethorDocs::Viewers do
  let(:title) { "T" }
  let(:one) { [AethorDocs::Page::Document.new(version: "v1", url: "v1.json")] }
  let(:two) { [AethorDocs::Page::Document.new(version: "v2", url: "v2.json"), *one] }

  def page(documents, **fields)
    AethorDocs::Page.new(title:, documents:, try_it: true, servers: [], asset_base: "assets", **fields)
  end

  it "has Scalar and RapiDoc" do
    expect(described_class.ids).to eq(%i[scalar rapidoc])
  end

  describe "the vendored bundles" do
    # SHA-256 (first 16 characters) of the published builds: Scalar API Reference 1.88.0 and RapiDoc 9.3.8 (npm).
    let(:pinned) do
      { "scalar/standalone.js" => "c2e44d4b56b81001", "rapidoc/rapidoc-min.js" => "affbd173a65e870e" }
    end

    it "are the published builds" do
      digest = ->(file) { Digest::SHA256.file(File.join(described_class::ROOT, file)).hexdigest[0, 16] }
      expect(pinned.keys.to_h { |file| [file, digest.call(file)] }).to eq(pinned)
    end

    it "carry their licence notices" do
      licences = described_class.all.map { |viewer| File.join(viewer.path, "#{viewer.bundle}.LICENSE.txt") }
      expect(licences).to all(satisfy { |path| File.file?(path) })
    end
  end

  describe AethorDocs::Viewers::Scalar do
    it "opens the one document" do
      expect(described_class.configuration(page(one)))
        .to include(url: "v1.json", telemetry: false, agent: { disabled: true })
    end

    it "offers a source per version" do
      expect(described_class.configuration(page(two))[:sources].map { |source| source[:url] })
        .to eq(%w[v2.json v1.json])
    end

    it "opens the newest source" do
      expect(described_class.configuration(page(two))[:sources].map { |source| source[:default] })
        .to eq([true, false])
    end

    context "without Try it" do
      it "hides the test request button" do
        expect(described_class.configuration(page(one, try_it: false))).to include(hideTestRequestButton: true)
      end
    end
  end

  describe AethorDocs::Viewers::Rapidoc do
    let(:attributes) { described_class.attributes(page(two)) }

    it "opens only the newest document" do
      expect(attributes).to include("spec-url" => "v2.json", "allow-spec-url-load" => "false", "allow-try" => "true")
    end

    it "loads no font from another host" do
      expect(attributes).to include("load-fonts" => "false")
    end

    it "takes the brand's dark colors" do
      expect(attributes).to include("theme" => "dark", "bg-color" => AethorDesign::Colors::VALUES["void"])
    end

    it "carries the light colors" do
      expect(JSON.parse(attributes["data-aethor-light"]))
        .to include("theme" => "light", "primary-color" => AethorDesign::Colors::VALUES["aether-deep"])
    end

    it "loads its bundle as a module" do
      expect(described_class.scripts.first).to eq(src: "rapidoc/rapidoc-min.js", type: "module")
    end
  end
end
