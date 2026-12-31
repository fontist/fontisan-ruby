# frozen_string_literal: true

require "fontisan"

module Fontisan
  # The Ruby face entry point: the fontisan gem's engine loads this file lazily
  # (FACE_ENTRY = "fontisan/ruby") when it probes a replaceable tier. It
  # registers the gem's :native and :ffi tiers with the engine registry; the
  # :ruby tier stays the fallback and the parity reference.
  module Ruby
    def self.register_tiers!
      Fontisan::Engine.register_tier(:native, Fontisan::Native)
      Fontisan::Engine.register_tier(:ffi, Fontisan::Ffi)
    end
  end
end

Fontisan::Ruby.register_tiers!
