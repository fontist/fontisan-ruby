# frozen_string_literal: true

require "spec_helper"

RSpec.describe Fontisan::Ruby do
  it "registers the native and ffi tiers with the fontisan engine registry" do
    expect(Fontisan::Engine.registered_tiers[:native]).to eq(described_class::Native)
    expect(Fontisan::Engine.registered_tiers[:ffi]).to eq(described_class::Ffi)
  end

  it "provides the tier contract on both tiers" do
    %i[available? supports? call].each do |method|
      expect(described_class::Native).to respond_to(method)
      expect(described_class::Ffi).to respond_to(method)
    end
  end

  it "is the tier the engine resolves for a supported font when native is selected" do
    skip "the native extension is not built" unless described_class::Native.available?

    font = corpus_font
    skip "corpus font not available" unless font

    with_engine_env("native", strict: "1") do
      expect(Fontisan::Engine.resolve(:read, font)).to eq(:native)
    end
  end

  it "is the tier the engine resolves for a supported font when ffi is selected" do
    skip "the ffi tier is not available" unless described_class::Ffi.available?

    font = corpus_font
    skip "corpus font not available" unless font

    with_engine_env("ffi", strict: "1") do
      expect(Fontisan::Engine.resolve(:read, font)).to eq(:ffi)
    end
  end
end
