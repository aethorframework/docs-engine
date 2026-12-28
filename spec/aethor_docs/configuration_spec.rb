# frozen_string_literal: true

RSpec.describe AethorDocs::Configuration do
  subject(:config) { described_class.new }

  describe "#viewer_class" do
    it "is Scalar by default" do
      expect(config.viewer_class).to eq(AethorDocs::Viewers::Scalar)
    end
  end

  describe "#viewer=" do
    it "refuses an unknown viewer" do
      expect { config.viewer = :swagger }
        .to raise_error(AethorDocs::ConfigurationError, /unknown viewer :swagger; one of scalar, rapidoc/)
    end
  end

  describe "#source=" do
    it "refuses an incomplete source" do
      expect { config.source = Object.new }.to raise_error(AethorDocs::ConfigurationError, /this one lacks versions/)
    end
  end

  describe "a viewer that takes the request" do
    it "answers the viewer it names for that request" do
      config.viewer = ->(request) { request == :one ? :rapidoc : :scalar }
      expect(config.viewer_class(:one)).to eq(AethorDocs::Viewers::Rapidoc)
    end

    it "refuses a viewer it does not know when asked" do
      config.viewer = ->(_request) { :swagger }
      expect { config.viewer_class(:any) }.to raise_error(AethorDocs::ConfigurationError, /unknown viewer/)
    end
  end

  describe "a source that takes the request" do
    it "refuses what it answers when that is not a source" do
      config.source = ->(_request) { Object.new }
      expect { config.source_for(:any) }.to raise_error(AethorDocs::ConfigurationError, /this one lacks versions/)
    end

    it "answers the source of each request" do
      source = AethorDocs::Sources::Files.new
      config.source = ->(_request) { source }
      expect(config.source_for(:any)).to be(source)
    end
  end

  describe "#access=" do
    it "refuses a policy it cannot call" do
      expect { config.access = :public }.to raise_error(AethorDocs::ConfigurationError, /call\(controller\)/)
    end
  end

  describe "#page" do
    let(:page) { config.page(asset_base: "/a", document_url: ->(version) { "/x/#{version}" }) }

    before do
      config.source = AethorDocs::Sources::Files.new(root: File.expand_path("../dummy", __dir__))
    end

    it "takes the source's title and servers" do
      expect(page).to have_attributes(title: "orders API", try_it: true, servers: ["https://api.sample.localhost"])
    end

    it "takes the source's URLs" do
      expect(page.documents.map(&:url)).to eq(%w[/api-docs/v2/swagger.yaml /api-docs/v1/swagger.yaml])
    end
  end
end
