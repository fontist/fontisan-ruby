# frozen_string_literal: true

require_relative "lib/fontisan/ruby/version"

Gem::Specification.new do |spec|
  spec.name = "fontisan-ruby"
  spec.version = Fontisan::Ruby::VERSION
  spec.authors = ["Ribose Inc."]
  spec.email = ["open.source@ribose.com"]

  spec.summary = "Ruby face of the Fontisan Rust engine (:native and :ffi tiers)"
  spec.description = <<~HEREDOC
    The Ruby face of the fontisan font engine: the :native engine tier
    (fontisan-rs through a magnus extension) and the :ffi engine tier (the
    fontisan-rs C ABI through a cdylib), registered with the fontisan gem's
    Engine tier registry. The fontisan gem carries the pure-Ruby tier, the
    fallback and parity reference.
  HEREDOC

  spec.homepage = "https://github.com/fontist/fontisan-ruby"
  spec.license = "BSD-3-Clause"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (f == __FILE__) || f.match(%r{\A(?:(?:bin|test|spec|features|corpus)/|\.(?:git|travis|circleci)|appveyor)})
    end
  end
  spec.require_paths = ["lib"]

  # Both tiers build at install: the magnus extension (the :native tier) and
  # the cdylib (the :ffi tier). Each extconf writes a no-op Makefile without
  # cargo, so a source install on a machine with no Rust toolchain still works
  # and the fontisan gem's :ruby tier serves. `ffi` stays off the runtime
  # dependencies: it is optional, and only the :ffi tier needs it.
  spec.extensions = ["ext/fontisan_native/extconf.rb", "ext/fontisan_cdylib/extconf.rb"]

  spec.add_dependency "fontisan", "~> 0.4.75"
  spec.add_dependency "rb_sys", "~> 0.9"
end
