# Adapted from Homebrew/homebrew-core at ecf7e9edd12b39eb25fbde38c53cd0073f0331a9.
# See docs/homebrew-core-LICENSE.txt for the Homebrew formula license.
class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  url "https://ziglang.org/download/0.17.1/zig-0.17.1.tar.xz"
  sha256 "1e89bf06610b769a8c77676c6c8d54b093a0db60f4891f2f91014829012f0e24"
  license "MIT"

  livecheck do
    url "https://ziglang.org/download/"
    regex(/href=.*?zig[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  depends_on "cmake" => :build
  # Homebrew checks linkage against keg names. Resolve the 23 aliases while
  # they point at unversioned kegs and keep selecting 23 after Core moves on.
  depends_on Formulary.canonical_name("lld@23")
  depends_on Formulary.canonical_name("llvm@23")

  on_macos do
    depends_on "z3"
    depends_on "zstd"
  end

  # https://github.com/Homebrew/homebrew-core/issues/209483
  skip_clean "lib/zig/libc/darwin/libSystem.tbd"

  # Backport Zig's LLVM 23 build and compiler changes until the stable release includes them.
  # Start with CMake discovery and the Clang library list.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/37b8e4fc8fd6752650e235fa0d69bb66ba66b4ed.diff"
    sha256 "9024c2bb5fddae2f4e145e97c48659091403e8cb7e6b950b39df826102a9d4dd"
    type :backport
  end

  # Adapt the Clang driver and archiver to the LLVM 23 APIs.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/b47534a8bfdd84a490780533ec86f179091f88bc.diff"
    sha256 "6a7634c93b95f4d8b8dfdc25faed00d27ffa8c0da8861d88830c7a10cbf88018"
    type :backport
  end

  # Keep the intrinsic headers in sync with Clang.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/eeb3b230d613ce7a8094829864e6af57198047fb.diff"
    sha256 "1fa57d903fbed7894380fc77bb283c63ae6acac3820b87572736e8c2215d39d3"
    type :backport
  end

  # Use the CPU models and features recognized by LLVM 23.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/53173d25ab8e79ecc14e2ca0af5626599123c0f0.diff"
    sha256 "5987c2920295509d72cba0744d4af85b4f24f276d5dff35b903c121c29423d6f"
    type :backport
  end

  # Match the Clang 23 command-line options.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/bcc451758ebac31b89007984f535019aa2cea48c.diff"
    sha256 "495e77a50dabd2917291fe74612355b99a8d11693f81efa78082a668d8f85fb9"
    type :backport
  end

  # Match the LLVM 23 target data layouts.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/16e1906e3de92c1a4000f4f082773c6b36a5febd.diff"
    sha256 "9c738b8e8fdf706efffd09468296095f0a6c15bb9d5fa7f4c972bb5dd651ad0a"
    type :backport
  end

  # Use the LLVM 23 address space mappings.
  patch do
    url "https://codeberg.org/api/v1/repos/ziglang/zig/git/commits/45a40c4fa8609de2a1e2cd9c6366e7f31def4fd7.diff"
    sha256 "8a1f65fce0c2037f0f12a15824c13f3e75253e70e53ede2ea27b0cc68d5215b4"
    type :backport
  end

  # Force Zig to use the system libc++ on Darwin. Without this, the vendored
  # libc++ gives `zig` a private std::error_code category that disagrees with
  # libLLVM.dylib's, breaking comparisons across the boundary — e.g. `zig ar`
  # can't create new archives with ZIG_SHARED_LLVM=ON.
  # https://github.com/Homebrew/homebrew-core/issues/278849
  patch do
    url "https://raw.githubusercontent.com/Homebrew/homebrew-core/ecf7e9edd12b39eb25fbde38c53cd0073f0331a9/Patches/zig/0.16.patch"
    sha256 "c07ea04c222248335cbcf8a676ec6339afcd7070ed313a1ba12499bba21e2c25"
    type :unofficial
  end

  deny_network_access!

  def install
    # Reduce max_rss to build on CI with less than 8GB memory available
    inreplace "build.zig", ".max_rss = 8_000_000_000,", ".max_rss = 6_900_000_000,"

    # Workaround for https://github.com/Homebrew/homebrew-core/pull/141453#discussion_r1320821081.
    # This will likely be fixed upstream by https://github.com/ziglang/zig/pull/16062.
    if OS.linux?
      ENV["NIX_LDFLAGS"] = ENV["HOMEBREW_RPATH_PATHS"].split(":")
                                                      .map { |p| "-rpath #{p}" }
                                                      .join(" ")
    end

    args = ["-DZIG_SHARED_LLVM=ON"]
    args << "-DZIG_TARGET_MCPU=#{Hardware.zig_cpu(ENV.effective_arch)}" if build.bottle?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello.zig").write <<~ZIG
      const std = @import("std");
      pub fn main(init: std.process.Init) !void {
          try std.Io.File.stdout().writeStreamingAll(init.io, "Hello, world!");
      }
    ZIG
    # Exercise LLVM even on architectures with a self-hosted backend.
    system bin/"zig", "build-exe", "hello.zig", "-fllvm"
    assert_equal "Hello, world!", shell_output("./hello")

    arches = ["aarch64", "x86_64"]
    systems = ["macos", "linux"]
    arches.each do |arch|
      systems.each do |os|
        system bin/"zig", "build-exe", "hello.zig", "-target", "#{arch}-#{os}", "--name", "hello-#{arch}-#{os}"
        assert_path_exists testpath/"hello-#{arch}-#{os}"
        file_output = shell_output("file --brief hello-#{arch}-#{os}").strip
        if os == "linux"
          assert_match(/\bELF\b/, file_output)
          assert_match(/\b#{arch.tr("_", "-")}\b/, file_output)
        else
          assert_match(/\bMach-O\b/, file_output)
          expected_arch = arch
          expected_arch = "arm64" if arch == "aarch64"
          assert_match(/\b#{expected_arch}\b/, file_output)
        end
      end
    end

    native_os = OS.mac? ? "macos" : OS.kernel_name.downcase
    native_arch = Hardware::CPU.arm? ? "aarch64" : Hardware::CPU.arch
    assert_equal "Hello, world!", shell_output("./hello-#{native_arch}-#{native_os}")

    # error: 'TARGET_OS_IPHONE' is not defined, evaluates to 0
    # https://github.com/ziglang/zig/issues/10377
    ENV.delete "CPATH"
    (testpath/"hello.c").write <<~C
      #include <stdio.h>
      int main() {
        fprintf(stdout, "Hello, world!");
        return 0;
      }
    C
    assert_match(/clang version 23\./, shell_output("#{bin}/zig cc --version"))
    system bin/"zig", "cc", "hello.c", "-o", "hello-c"
    assert_equal "Hello, world!", shell_output("./hello-c")

    # Regression test for `zig ar` creating a new archive.
    # https://github.com/Homebrew/homebrew-core/issues/278849
    system bin/"zig", "cc", "-c", "hello.c", "-o", "hello.o"
    system bin/"zig", "ar", "rcs", "test.a", "hello.o"
    assert_path_exists testpath/"test.a"

    return unless OS.mac?

    # Guards against `zig` vendoring its own libc++. Before removing,
    # confirm the binary has no private libc++ of its own.
    # https://github.com/Homebrew/homebrew-core/issues/278849
    require "utils/linkage"
    [
      "/usr/lib/libc++.1.dylib",
      formula_opt_lib("llvm@23")/"libLLVM.dylib",
      formula_opt_lib("lld@23")/"liblldCommon.dylib",
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"zig", library), "No linkage with #{library}!"
    end
  end
end
