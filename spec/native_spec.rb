# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe Fontisan::Ruby::Native do
  let(:available) { described_class.available? }

  it "talks to the extension ABI and engine version the face gem expects" do
    skip "the native extension is not built" unless available

    expect(described_class::ABI_VERSION).to eq(3)
    expect(described_class.extension_abi_version).to eq(described_class::ABI_VERSION)
    expect(described_class::ENGINE_REV).to eq("0.1.2")
    expect(described_class.extension_engine_rev).to eq(described_class::ENGINE_REV)
  end

  it "matches the Ruby tier's read result for a corpus font" do
    skip "the native extension is not built" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    native = with_engine_env("native", strict: "1") do
      Fontisan::Reference.read(font, mode: :metadata, lazy: true).map(&:data)
    end
    ruby = with_engine_env("ruby") do
      Fontisan::Reference.read(font, mode: :metadata, lazy: true).map(&:data)
    end

    expect(native).to eq(ruby)
  end

  it "matches the Ruby tier's audit result for a corpus font" do
    skip "the native extension is not built" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    native = with_engine_env("native", strict: "1") do
      Fontisan::Reference.audit(font, validate: false).map(&:data)
    end
    ruby = with_engine_env("ruby") do
      Fontisan::Reference.audit(font, validate: false).map(&:data)
    end

    expect(native).to eq(ruby)
  end

  it "converts a corpus font to WOFF2 and reads it back" do
    skip "the native extension is not built" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    with_engine_env("native", strict: "1") do
      Dir.mktmpdir("fontisan-native-") do |dir|
        output = File.join(dir, "out.woff2")
        result = Fontisan::Reference.convert(font, output: output, to: :woff2,
                                                   timestamp: Time.at(1_700_000_000).utc)
        expect(result.data["success"]).to be(true)
        expect(File.binread(output, 4)).to eq("wOF2")
      end
    end
  end

  it "reports itself unavailable to a non-main Ractor" do
    skip "the native extension is not built" unless available

    expect(described_class.supports?(:read, nil)).to be(false)
  end
end
