cask "ghostgram" do
  version "6.8.2"
  sha256 "8d386f3e671e41bebb4bdf519b5f2294c68c3feacf18fd41635945560fbc0fcc"

  url "https://github.com/ichmagmaus111/GhostgramPC/releases/download/ghostgram-#{version}/Ghostgram-macOS-arm64.dmg"
  name "Ghostgram Desktop"
  desc "Telegram Desktop fork with additional privacy controls"
  homepage "https://github.com/ichmagmaus111/GhostgramPC"

  livecheck do
    url :url
    regex(/^ghostgram-(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  app "Ghostgram.app"

  uninstall quit: "com.ghostgram.desktop"

  zap trash: [
    "~/Library/Caches/com.ghostgram.desktop",
    "~/Library/Preferences/com.ghostgram.desktop.plist",
    "~/Library/Saved Application State/com.ghostgram.desktop.savedState",
  ]

  caveats <<~EOS
    macOS reports a revoked signing certificate for Ghostgram Desktop 6.8.2.
    Gatekeeper blocks launch. Leave macOS protections enabled and wait for a trusted build.
  EOS
end
