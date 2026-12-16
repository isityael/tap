# Adapted from Homebrew/homebrew-core at 6a5f376714691c33435f0412c39631dead89eafc.
# See docs/homebrew-core-LICENSE.txt for the Homebrew formula license.
class CargoZigbuild < Formula
  desc "Compile Cargo project with zig as linker"
  homepage "https://github.com/rust-cross/cargo-zigbuild"
  url "https://github.com/rust-cross/cargo-zigbuild/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "b77bc4ba86a8029a1a876c707e3bb1caeacf0e2670d0c96d8ac09f404a30dcad"
  license "MIT"
  head "https://github.com/rust-cross/cargo-zigbuild.git", branch: "main"

  depends_on "rust" => :build
  depends_on "rustup" => :test
  depends_on "isityael/tap/zig"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Remove errant CPATH environment variable for `cargo zigbuild` test
    # https://github.com/ziglang/zig/issues/10377
    ENV.delete "CPATH"
    ENV.delete "RUSTFLAGS"

    # cargo-zigbuild otherwise probes Python's ziglang package before PATH.
    zig = formula_opt_bin("zig")/"zig"
    ENV["CARGO_ZIGBUILD_ZIG_COMMAND"] = zig
    assert_match(/clang version 23\./, shell_output("#{zig} cc --version"))

    ENV["RUSTUP_HOME"] = testpath/".rustup"
    ENV["CARGO_HOME"] = testpath/".cargo"
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "stable"
    system "rustup", "target", "add", "aarch64-unknown-linux-gnu"

    system "cargo", "new", "hello_world", "--bin"
    cd "hello_world" do
      system "cargo", "zigbuild", "--target", "aarch64-unknown-linux-gnu"
      binary = "target/aarch64-unknown-linux-gnu/debug/hello_world"
      assert_match(/ELF.*(?:aarch64|ARM64)/i, shell_output("file --brief #{binary}"))
    end
  end
end
