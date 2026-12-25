# frozen_string_literal: true

require_relative "../../dev/compress"

RSpec.describe Dev::Compress do
  include TmpRoot

  let(:compress) { described_class.new(viewers: [viewer]) }
  let(:bundle) { File.join(root, "bundle.js") }

  let(:viewer) do
    path = root
    Class.new(AethorDocs::Viewers::Viewer) do
      define_singleton_method(:id) { :fake }
      define_singleton_method(:bundle) { "bundle.js" }
      define_singleton_method(:path) { path }
    end
  end

  before do
    File.write(bundle, "console.log('aethor');\n" * 50)
  end

  it "writes copies that hold the bundle" do
    compress.write
    expect(compress.problems).to eq([])
  end

  it "writes the same gzip twice" do
    compress.write
    first = File.binread("#{bundle}.gz")
    compress.write
    expect(File.binread("#{bundle}.gz")).to eq(first)
  end

  it "reports a missing copy" do
    expect(compress.problems)
      .to eq(["#{bundle}.gz: missing (run bin/compress)", "#{bundle}.br: missing (run bin/compress)"])
  end

  it "reports a copy of an older bundle" do
    compress.write
    File.write(bundle, "console.log('newer');\n")
    expect(compress.problems).to all(include("does not hold bundle.js"))
  end

  it "keeps the vendored copies current" do
    expect(described_class.new.problems).to eq([])
  end
end
