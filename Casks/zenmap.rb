cask "zenmap" do
  version "7.993"
  sha256 "960390c3150a913c78aad84ae2b6b7a796aa2a63e0d25a5b3128b6bf4420c24a"

  url "https://nmap.org/dist/nmap-#{version}.dmg"
  name "Zenmap"
  desc "Multi-platform graphical interface for official Nmap Security Scanner"
  homepage "https://nmap.org/zenmap/"

  livecheck do
    url "https://nmap.org/download.html#macosx"
    regex(/href=["']?[^"'\s>]*?nmap[._-]v?(\d+(?:\.\d+)+)\.dmg\b/i)
  end

  depends_on :macos

  pkg "nmap-#{version}.mpkg"

  uninstall quit:    "org.insecure.Zenmap",
            pkgutil: [
              "org.insecure.nmap",
              "org.insecure.nmap.ncat",
              "org.insecure.nmap.nping",
              "org.insecure.nmap.zenmap",
            ],
            delete:  "/Applications/Zenmap.app"

  zap trash: [
    "~/.zenmap",
    "~/Library/Preferences/org.insecure.Zenmap.plist",
    "~/Library/Saved Application State/org.insecure.Zenmap.savedState",
  ]

  caveats do
    requires_rosetta
  end
end
