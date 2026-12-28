# frozen_string_literal: true

RSpec.describe AethorDocs::PagesController do
  include DummyApp

  let(:assets) { "/docs/assets/#{AethorDocs::VERSION}" }

  # Rails reads the controller's own `config` for its logger (ActiveRecord's controller runtime logs every
  # render), so the engine's configuration must not take that name.
  it "keeps the configuration Rails gives a controller" do
    expect(described_class.new.config).to be_a(ActiveSupport::InheritableOptions)
  end

  describe "GET the page" do
    let(:body) { last_response.body }

    context "with the defaults" do
      before do
        get "/docs"
      end

      it "titles it after the document" do
        expect(body).to include("<title>orders API</title>", %(data-app-name="orders API"))
      end

      it "links the brand" do
        expect(body).to include(%(href="#{assets}/aethor/css/brand.css"), %(src="#{assets}/aethor/js/brand.js"))
      end

      it "draws Scalar" do
        expect(body).to include(%(src="#{assets}/scalar/standalone.js"))
      end

      it "opens the newest version" do
        expect(body).to include("&quot;url&quot;:&quot;/api-docs/v2/swagger.yaml&quot;,&quot;default&quot;:true")
      end

      it "allows only its own origin" do
        expect(last_response.headers["content-security-policy"]).to include("default-src 'self'", "script-src 'self';")
      end

      it "lets Try it reach the servers" do
        expect(last_response.headers["content-security-policy"])
          .to include("connect-src 'self' https://api.sample.localhost")
      end
    end

    context "with RapiDoc as the viewer" do
      before do
        AethorDocs.configure { |config| config.viewer = :rapidoc }
        get "/docs"
      end

      it "draws RapiDoc" do
        expect(body).to include("<rapi-doc", %(src="#{assets}/rapidoc/rapidoc-min.js" type="module"))
      end

      it "opens the newest version" do
        expect(body).to include(%(spec-url="/api-docs/v2/swagger.yaml"))
      end
    end

    context "with a title of the app" do
      before do
        AethorDocs.configure { |config| config.title = "Shop" }
        get "/docs"
      end

      it "takes it" do
        expect(body).to include("<title>Shop</title>", %(data-app-name="Shop"))
      end
    end

    context "with a viewer and a source that take the request" do
      let(:source) do
        Struct.new(:title) do
          def versions = ["v1"]

          def try_it? = false

          def servers = []

          def url(_version) = nil

          def document(_version) = nil
        end
      end

      before do
        AethorDocs.configure do |config|
          config.viewer = ->(request) { request.params["workspace"] == "acme" ? :rapidoc : :scalar }
          config.source = ->(request) { source.new("API of #{request.params["workspace"]}") }
        end
        get "/docs?workspace=acme"
      end

      it "asks the viewer for the request" do
        expect(last_response.body).to include(%(src="#{assets}/rapidoc/))
      end

      it "asks the source for the request" do
        expect(last_response.body).to include("<title>API of acme</title>")
      end
    end

    context "when the access policy stops it" do
      before do
        AethorDocs.configure { |config| config.access = ->(controller) { controller.head(:not_found) } }
        get "/docs"
      end

      it "answers 404" do
        expect(last_response.status).to eq(404)
      end
    end
  end

  describe "GET a document" do
    context "with a source that gives the documents" do
      let(:source) do
        Class.new do
          def versions = ["v1"]

          def title = "Workspace API"

          def try_it? = false

          def servers = []

          def url(_version) = nil

          def document(version) = { "openapi" => "3.0.3", "info" => { "version" => version } }
        end.new
      end

      before do
        AethorDocs.configure { |config| config.source = source }
      end

      it "serves them" do
        get "/docs/openapi/v1.json"
        expect(JSON.parse(last_response.body)).to eq("openapi" => "3.0.3", "info" => { "version" => "v1" })
      end

      it "points the page at them" do
        get "/docs"
        expect(last_response.body).to include("&quot;url&quot;:&quot;/docs/openapi/v1.json&quot;")
      end

      it "hides Try it without servers" do
        get "/docs"
        expect(last_response.body).to include("hideTestRequestButton")
      end

      it "answers 404 for another version" do
        get "/docs/openapi/v9.json"
        expect(last_response.status).to eq(404)
      end
    end

    context "with a source that gives URLs" do
      it "answers 404" do
        get "/docs/openapi/v1.json"
        expect(last_response.status).to eq(404)
      end
    end
  end
end
