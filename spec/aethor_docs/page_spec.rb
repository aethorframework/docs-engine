# frozen_string_literal: true

RSpec.describe AethorDocs::Page do
  def document(version) = described_class::Document.new(version:, url: "#{version}.json")

  def page(**fields)
    documents = [document("v2"), document("v1")]
    described_class.new(title: "T", documents:, try_it: true, servers: [], asset_base: "assets", **fields)
  end

  describe "#default" do
    it "is the first document" do
      expect(page.default.version).to eq("v2")
    end
  end

  describe "#single?" do
    it "is true with one version" do
      expect(page(documents: [document("v1")])).to be_single
    end
  end

  describe "#asset" do
    it "starts from the asset base" do
      expect(page.asset("aethor/css/brand.css")).to eq("assets/aethor/css/brand.css")
    end
  end

  describe "#connect_origins" do
    it "gives each server's origin once" do
      servers = %w[https://api.example.com/v1 https://api.example.com/v2]
      expect(page(servers:).connect_origins).to eq(%w[https://api.example.com])
    end

    it "keeps a port that is not the default" do
      expect(page(servers: %w[http://localhost:3000/api]).connect_origins).to eq(%w[http://localhost:3000])
    end

    it "leaves out what is not an http URL" do
      expect(page(servers: ["/api", "ftp://files.example.com", "http://[bad"]).connect_origins).to eq([])
    end

    context "without Try it" do
      it "is empty" do
        expect(page(servers: ["https://api.example.com"], try_it: false).connect_origins).to eq([])
      end
    end
  end
end
