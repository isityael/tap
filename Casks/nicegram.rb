cask "nicegram" do
  version "1.0.1"
  sha256 "e69959ff2f02a62edfe6df4ed4fcdcc9d32e59a4cd3199f78eb1acee68cd7d9d"

  url "https://static.nicegram.cloud/desktop-versions/Nicegram+Desktop.dmg"
  name "Nicegram Desktop"
  desc "Telegram client with support for multiple accounts"
  homepage "https://nicegram.me/download"

  livecheck do
    url :url
    strategy :extract_plist do |items|
      items["com.mobyrix.Nicegram"]&.short_version
    end
  end

  depends_on :macos

  app "Nicegram Desktop.app"

  uninstall quit: "com.mobyrix.Nicegram"

  zap trash: [
    "~/Library/Caches/com.mobyrix.Nicegram",
    "~/Library/Preferences/com.mobyrix.Nicegram.plist",
    "~/Library/Saved Application State/com.mobyrix.Nicegram.savedState",
  ]
end
