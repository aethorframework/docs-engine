# frozen_string_literal: true

RSpec.describe AethorDocs::AssetServer do
  include DummyApp

  let(:base) { "/docs/assets/#{AethorDocs::VERSION}" }
  let(:bundle) { File.join(AethorDocs::Viewers::Scalar.path, "standalone.js") }

  it "serves the design system's brand" do
    get "#{base}/aethor/css/brand.css"
    expect(last_response.body.b).to eq(File.binread(File.join(AethorDesign::Assets::ROOT, "css/brand.css")))
  end

  it "caches a file for a year" do
    get "#{base}/rapidoc/aethor.js"
    expect(last_response.headers)
      .to include("cache-control" => "public, max-age=31536000, immutable", "vary" => "accept-encoding")
  end

  context "when the client accepts brotli" do
    it "sends the brotli copy" do
      get "#{base}/scalar/standalone.js", {}, "HTTP_ACCEPT_ENCODING" => "gzip, br"
      expect(last_response.headers).to include("content-encoding" => "br", "content-type" => "text/javascript")
    end
  end

  context "when the client accepts only gzip" do
    it "sends the gzip copy" do
      get "#{base}/scalar/standalone.js", {}, "HTTP_ACCEPT_ENCODING" => "gzip"
      expect(Zlib.gunzip(last_response.body)).to eq(File.binread(bundle))
    end
  end

  context "without an accepted encoding" do
    it "sends the bundle as it is" do
      get "#{base}/scalar/standalone.js"
      expect(last_response.headers).not_to include("content-encoding")
    end
  end

  context "with a path out of the tree" do
    it "answers 404" do
      get "#{base}/scalar/../../lib/aethor_docs.rb"
      expect(last_response.status).to eq(404)
    end
  end

  context "with an unknown directory" do
    it "answers 404" do
      get "#{base}/lib/aethor_docs.rb"
      expect(last_response.status).to eq(404)
    end
  end
end
