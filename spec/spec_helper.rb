# frozen_string_literal: true

require "fontisan"
require "fontisan/ruby"

module FaceSpecHelpers
  # Run a block with FONTISAN_ENGINE / FONTISAN_ENGINE_STRICT set, restoring
  # both and the engine state afterwards.
  def with_engine_env(selection, strict: "0")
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

  # A font for the tier parity checks: a corpus font when one is available
  # (FONTISAN_CORPUS_FONT / FONTISAN_CORPUS_DIR), else the committed synthetic
  # test font.
  def corpus_font
    candidates = [
      ENV["FONTISAN_CORPUS_FONT"],
      ENV["FONTISAN_CORPUS_DIR"] && File.join(ENV["FONTISAN_CORPUS_DIR"], "corpus",
                                              "fonts", "source-sans-3-regular-ttf",
                                              "SourceSans3-Regular.ttf"),
      File.expand_path("../../corpus/fonts/source-sans-3-regular-ttf/SourceSans3-Regular.ttf", __dir__),
      File.expand_path("fixtures/kern-test.ttf", __dir__)
    ].compact
    candidates.find { |path| File.file?(path) }
  end
end

RSpec.configure do |config|
  config.include FaceSpecHelpers
  config.expect_with(:rspec) { |c| c.syntax = :expect }
end
