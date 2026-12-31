# frozen_string_literal: true

require "fontisan"
require "fontisan/ruby/version"

module Fontisan
  # The Ruby face of the fontisan engine: the :native tier (the fontisan-rs
  # engine through a magnus extension) and the :ffi tier (the fontisan-rs C ABI
  # through a cdylib), both built from the published `fontisan` crate on
  # crates.io. The pure-Ruby tier lives in the fontisan gem and stays the
  # fallback and the parity reference.
  #
  # The fontisan gem's Engine loads this file lazily (FACE_ENTRY =
  # "fontisan/ruby") when it probes a replaceable tier; this file registers
  # the face's tiers with Engine.register_tier.
  module Ruby
    autoload :ByteOps, "fontisan/ruby/byte_ops"
    autoload :Ffi, "fontisan/ruby/ffi"
    autoload :FfiPlatform, "fontisan/ruby/ffi_platform"
    autoload :Native, "fontisan/ruby/native"

    # Register the face's tiers with the fontisan gem's engine registry.
    # Called at load, after the engine has been required.
    def self.register_tiers!
      Fontisan::Engine.register_tier(:native, Native)
      Fontisan::Engine.register_tier(:ffi, Ffi)
    end
  end
end

Fontisan::Ruby.register_tiers!
