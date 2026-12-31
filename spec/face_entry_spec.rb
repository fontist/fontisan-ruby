# frozen_string_literal: true

require "tmpdir"
require "fontisan"
require "fontisan/ruby"

RSpec.describe "fontisan Ruby face entry" do
  let(:fixture) { File.expand_path("fixtures/kern-test.ttf", __dir__) }

  def with_engine(selection, strict: "1")
    keys = %w[FONTISAN_ENGINE FONTISAN_ENGINE_STRICT]
    saved = ENV.to_h.slice(*keys)
    ENV["FONTISAN_ENGINE"] = selection
    ENV["FONTISAN_ENGINE_STRICT"] = strict
    Fontisan::Engine.reset!
    yield
  ensure
    keys.each { |key| saved.key?(key) ? ENV[key] = saved[key] : ENV.delete(key) }
    Fontisan::Engine.reset!
  end

  it "exposes the gem version" do
    expect(Fontisan::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end

  it "provides the fontisan entry point" do
    faces = Fontisan::Reference.read(fixture, mode: :metadata, lazy: true).map(&:data)
    expect(faces).not_to be_empty
  end

  it "registers the native and ffi tiers" do
    expect(Fontisan::Engine.registered_tiers[:native]).to eq(Fontisan::Native)
    expect(Fontisan::Engine.registered_tiers[:ffi]).to eq(Fontisan::Ffi)
  end

  it "serves the :native tier with the engine version it was built from" do
    skip "native extension not built" unless Fontisan::Native.available?

    expect(Fontisan::Native::ABI_VERSION).to eq(3)
    expect(Fontisan::Native::ENGINE_REV).to eq("0.1.3")
    expect(Fontisan::Native.extension_engine_rev).to eq(Fontisan::Native::ENGINE_REV)
    native = with_engine("native") { Fontisan::Reference.read(fixture, mode: :metadata, lazy: true).map(&:data) }
    ruby = with_engine("ruby") { Fontisan::Reference.read(fixture, mode: :metadata, lazy: true).map(&:data) }
    expect(native).to eq(ruby)
    with_engine("native") do
      Dir.mktmpdir("fontisan-native-") do |dir|
        out = File.join(dir, "out.woff2")
        result = Fontisan::Reference.convert(fixture, output: out, to: :woff2,
                                                      timestamp: Time.at(1_700_000_000).utc)
        expect(result.success?).to be(true)
        expect(File.binread(out, 4)).to eq("wOF2")
      end
    end
  end

  it "serves the :ffi tier with the engine version it was built from" do
    skip "ffi tier not available" unless Fontisan::Ffi.available?

    ffi = with_engine("ffi") { Fontisan::Reference.read(fixture, mode: :metadata, lazy: true).map(&:data) }
    ruby = with_engine("ruby") { Fontisan::Reference.read(fixture, mode: :metadata, lazy: true).map(&:data) }
    expect(ffi).to eq(ruby)
    with_engine("ffi") do
      Dir.mktmpdir("fontisan-ffi-") do |dir|
        out = File.join(dir, "out.woff2")
        result = Fontisan::Reference.convert(fixture, output: out, to: :woff2,
                                                      timestamp: Time.at(1_700_000_000).utc)
        expect(result.success?).to be(true)
        expect(File.binread(out, 4)).to eq("wOF2")
      end
    end
  end
end
