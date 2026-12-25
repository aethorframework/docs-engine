# frozen_string_literal: true

RSpec.describe AethorDocs::Access::Environment do
  subject(:access) { described_class.new(environment: -> { environment }, env:) }

  let(:env) { { described_class::USER => "docs", described_class::PASSWORD => "secret" } }

  let(:controller) do
    instance_double(AethorDocs::PagesController, head: nil, authenticate_or_request_with_http_basic: true)
  end

  context "when the app runs in development" do
    let(:environment) { "development" }

    it "lets anyone read the page" do
      access.call(controller)
      expect(controller).not_to have_received(:head)
    end
  end

  context "when the app runs in production" do
    let(:environment) { "production" }

    it "answers 404, even with credentials" do
      access.call(controller)
      expect(controller).to have_received(:head).with(:not_found)
    end
  end

  context "when the app runs in staging" do
    let(:environment) { "staging" }

    it "asks for the credentials" do
      access.call(controller)
      expect(controller).to have_received(:authenticate_or_request_with_http_basic).with("API docs")
    end

    it "accepts the right credentials only" do
      allow(controller).to receive(:authenticate_or_request_with_http_basic) do |&check|
        [check.call("docs", "secret"), check.call("docs", "wrong")]
      end
      expect(access.call(controller)).to eq([true, false])
    end

    context "without credentials" do
      let(:env) { {} }

      it "answers 404" do
        access.call(controller)
        expect(controller).to have_received(:head).with(:not_found)
      end
    end
  end
end
