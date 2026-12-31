# frozen_string_literal: true

# Builds the :native tier (ext/fontisan_native, magnus + rb-sys) into
# lib/fontisan/ruby/native/ with `rake compile`. Needs a Rust toolchain:
# without cargo (or the rb_sys gem) the task is not defined and every other
# task still loads.
cargo = begin
  system("cargo", "--version", out: File::NULL, err: File::NULL)
rescue SystemCallError
  false
end

rust_target = ENV["CARGO_BUILD_TARGET"] || ENV["RUST_TARGET"] || ENV.fetch("RUBY_TARGET", nil)
if rust_target.to_s.include?("musl") && !ENV.fetch("RUSTFLAGS", "").include?("crt-static")
  ENV["RUSTFLAGS"] = [ENV.fetch("RUSTFLAGS", nil), "-C target-feature=-crt-static"].compact.join(" ")
end

if cargo
  begin
    require "rb_sys/extensiontask"

    RbSys::ExtensionTask.new("fontisan_native", Gem::Specification.load("fontisan-ruby.gemspec")) do |ext|
      ext.ext_dir = "ext/fontisan_native"
      ext.lib_dir = "lib/fontisan/ruby/native"
    end
  rescue LoadError
    # rb_sys / rake-compiler absent: nothing to compile.
  end
end
