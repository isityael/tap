# typed: false
# frozen_string_literal: true

require "language/node"

class FastCli < Formula
  desc "Test your internet connection speed using Netflix's fast.com"
  homepage "https://github.com/sindresorhus/fast-cli"
  url "https://registry.npmjs.org/fast-cli/-/fast-cli-6.0.0.tgz"
  sha256 "7b0026d3bfdea5e236abb2ee5bbef8702d1daf02554262cb2fc343e4a6e19e7c"
  license "MIT"
  revision 1

  depends_on "node"

  def install
    ENV["PUPPETEER_SKIP_DOWNLOAD"] = "true"
    system "npm", "install", *std_npm_args
    # Prune non-native prebuilt binaries to produce relocatable bottles
    prebuild_glob = "#{libexec}/lib/node_modules/**/prebuilds/*"
    if Hardware::CPU.arm?
      rm_r(Dir[File.join(prebuild_glob, "*-x64*")])
    elsif Hardware::CPU.intel?
      rm_r(Dir[File.join(prebuild_glob, "*-arm64*")])
    end
    # Never ship iOS simulator prebuilds
    rm_r(Dir[File.join(prebuild_glob, "ios-*")])
    # Symlink all npm binaries first
    bin.install_symlink Dir["#{libexec}/bin/*"]

    fast_bin = bin/"fast"
    fast_bin.unlink if fast_bin.exist?

    # Replace 'fast' with a wrapper that sets a Chrome executable if available
    fast_bin.write <<~EOS
      #!/bin/bash
      set -e
      if [ -z "$PUPPETEER_EXECUTABLE_PATH" ]; then
        candidates=(
          "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
          "/Applications/Google Chrome Beta.app/Contents/MacOS/Google Chrome Beta"
          "/Applications/Google Chrome Dev.app/Contents/MacOS/Google Chrome Dev"
          "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary"
        )
        for c in "${candidates[@]}"; do
          if [ -x "$c" ]; then
            export PUPPETEER_EXECUTABLE_PATH="$c"
            break
          fi
        done
      fi
      exec "#{libexec}/bin/fast" "$@"
    EOS
    fast_bin.chmod 0755
  end

  def caveats
    <<~EOS
      fast-cli uses Puppeteer to control Chrome. It uses an installed Chrome
      under /Applications on macOS, or downloads Chrome for Testing on first use.
      Set PUPPETEER_EXECUTABLE_PATH to use a specific Chrome executable.
    EOS
  end

  test do
    output = shell_output("#{bin}/fast --help")
    assert_match "Usage", output
  end
end
