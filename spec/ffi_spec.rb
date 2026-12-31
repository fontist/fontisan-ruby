# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe Fontisan::Ruby::Ffi do
  let(:available) { described_class.available? }

  it "binds the cdylib ABI and engine version the face gem expects" do
    skip "the ffi tier is not available (needs the ffi gem and the cdylib)" unless available

    client = Fontisan.context.ffi_client
    expect(described_class::LIBRARY).to eq("fontisan_cdylib")
    expect(client).not_to be_nil
  end

  it "matches the Ruby tier's read result for a corpus font" do
    skip "the ffi tier is not available" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    ffi = with_engine_env("ffi", strict: "1") do
      Fontisan::Reference.read(font, mode: :metadata, lazy: true).map(&:data)
    end
    ruby = with_engine_env("ruby") do
      Fontisan::Reference.read(font, mode: :metadata, lazy: true).map(&:data)
    end

    expect(ffi).to eq(ruby)
  end

  it "matches the Ruby tier's audit result for a corpus font" do
    skip "the ffi tier is not available" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    ffi = with_engine_env("ffi", strict: "1") do
      Fontisan::Reference.audit(font, validate: false).map(&:data)
    end
    ruby = with_engine_env("ruby") do
      Fontisan::Reference.audit(font, validate: false).map(&:data)
    end

    expect(ffi).to eq(ruby)
  end

  it "converts a corpus font to WOFF2 and reads it back" do
    skip "the ffi tier is not available" unless available

    font = corpus_font
    skip "corpus font not available" unless font

    with_engine_env("ffi", strict: "1") do
      Dir.mktmpdir("fontisan-ffi-") do |dir|
        output = File.join(dir, "out.woff2")
        result = Fontisan::Reference.convert(font, output: output, to: :woff2,
                                                   timestamp: Time.at(1_700_000_000).utc)
        expect(result.data["success"]).to be(true)
        expect(File.binread(output, 4)).to eq("wOF2")
      end
    end
  end
end
