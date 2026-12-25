# frozen_string_literal: true

RSpec.describe AethorDocs::Sources::Files do
  include TmpRoot

  subject(:source) { described_class.new(root:, env: {}) }

  def write(version, document)
    FileUtils.mkdir_p(File.join(root, "swagger", version))
    File.write(File.join(root, "swagger", version, "swagger.yaml"), document.to_yaml)
  end

  describe "#versions" do
    it "lists them newest first, by number" do
      %w[v2 v10 v1].each { |version| write(version, {}) }
      expect(source.versions).to eq(%w[v10 v2 v1])
    end

    it "gives v1 without documents" do
      expect(source.versions).to eq(["v1"])
    end
  end

  describe "#url" do
    it "is where rswag-api serves the document" do
      expect(source.url("v2")).to eq("/api-docs/v2/swagger.yaml")
    end

    it "follows the template it is given" do
      expect(described_class.new(root:, url: "/openapi/%<version>s.yaml").url("v1")).to eq("/openapi/v1.yaml")
    end
  end

  describe "#title" do
    it "is the newest title, without version" do
      write("v2", "info" => { "title" => "orders API V2", "version" => "v2" })
      expect(source.title).to eq("orders API")
    end

    it "is the workspace's name for it" do
      named = described_class.new(root:, env: { described_class::DISPLAY_NAME => "Orders" })
      expect(named.title).to eq("Orders")
    end

    it "is API docs without a document" do
      expect(source.title).to eq("API docs")
    end

    it "is API docs for an unreadable file" do
      FileUtils.mkdir_p(File.join(root, "swagger", "v1"))
      File.write(File.join(root, "swagger", "v1", "swagger.yaml"), "info: [")
      expect(source.title).to eq("API docs")
    end
  end

  describe "#servers" do
    it "lists each server once" do
      write("v1", "servers" => [{ "url" => "https://api.example.com" }])
      write("v2", "servers" => [{ "url" => "https://api.example.com" }, { "url" => "http://localhost:3000" }])
      expect(source.servers).to contain_exactly("https://api.example.com", "http://localhost:3000")
    end
  end

  it "lets Try it reach the app" do
    expect(source).to be_try_it
  end
end
