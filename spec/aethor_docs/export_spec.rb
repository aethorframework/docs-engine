# frozen_string_literal: true

RSpec.describe AethorDocs::Export do
  include TmpRoot

  let(:documents) { [{ version: "v2", url: "openapi/v2.json" }, { "version" => "v1", "url" => "openapi/v1.json" }] }
  let(:html) { File.read(File.join(root, "index.html")) }

  def export(**options)
    AethorDocs.export(directory: root, title: "Orders API", documents:, **options)
  end

  describe ".call" do
    it "writes every file the page links" do
      files = export
      expect(html.scan(/(?:href|src)="([^"]+)"/).flatten - files).to eq([])
    end

    it "links them by relative URLs" do
      export
      expect(html.scan(/(?:href|src)="([^"]+)"/).flatten).to all(start_with("assets/"))
    end

    it "copies the compressed bundles" do
      expect(export).to include("assets/scalar/standalone.js.br", "assets/scalar/standalone.js.gz")
    end

    it "escapes the title" do
      AethorDocs.export(directory: root, title: "<Orders>", documents:)
      expect(html).to include("<title>&lt;Orders&gt;</title>")
    end

    context "with RapiDoc" do
      it "draws it with a version selector" do
        export(viewer: :rapidoc)
        expect(html).to include(%(<rapi-doc), %(<option value="openapi/v1.json">v1</option>))
      end
    end

    context "without Try it" do
      it "hides the test request button" do
        export(try_it: false)
        expect(html).to include("hideTestRequestButton")
      end
    end

    context "with an unknown viewer" do
      it "raises" do
        expect { export(viewer: :swagger) }.to raise_error(AethorDocs::ConfigurationError)
      end
    end
  end
end
