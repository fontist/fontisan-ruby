# frozen_string_literal: true

# The :ffi tier's shared library: build ext/fontisan_cdylib with cargo and
# install it under lib/fontisan/ruby/ffi/.
namespace :cdylib do
  desc "Build ext/fontisan_cdylib with cargo and install it under lib/fontisan/ruby/ffi/"
  task :build do
    require "rbconfig"
    require "fileutils"
    ext = File.expand_path("../ext/fontisan_cdylib", __dir__)
    triple = ENV["CARGO_BUILD_TARGET"] || ENV.fetch("RUST_TARGET", nil)
    if triple.nil? && ENV.key?("RUBY_TARGET") # a cross build outside rb-sys-dock
      require "rb_sys/toolchain_info"
      triple = RbSys::ToolchainInfo.new(ENV.fetch("RUBY_TARGET")).rust_target
    end
    args = ["cargo", "build", "--release", "--locked", "--manifest-path", File.join(ext, "Cargo.toml")]
    args += ["--target", triple] if triple
    sh(*args)
    release = File.join(ENV.fetch("CARGO_TARGET_DIR", File.join(ext, "target")), triple.to_s, "release")
    built = Dir[File.join(release, "{lib,}fontisan_cdylib.{so,dylib,dll}")].first
    abort "cdylib not found under #{release}" unless built

    dest = File.expand_path("../lib/fontisan/ruby/ffi", __dir__)
    FileUtils.mkdir_p(dest)
    FileUtils.cp(built, dest)
  end
end
