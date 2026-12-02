cask "yoursecurecloud" do
  version "9.0.21"
  sha256 :no_check

  url "https://139578804.fs1.hubspotusercontent-eu1.net/hubfs/139578804/securecloud-sync-client-macos.dmg"
  name "YourSecureCloud"
  desc "Cloud sync client for YourSecureCloud (Seafile-based)"
  homepage "https://www.securecloud.de/"

  # The official download is versionless and has no release feed.
  # Version discovered from CFBundleShortVersionString in the DMG.
  # To check for updates: mount the DMG and inspect Info.plist.

  conflicts_with cask: "seafile-client"
  depends_on macos: :big_sur

  app "SecureCloud Client.app"

  uninstall quit: "de.securecloud.client"

  zap trash: [
    "~/Library/Preferences/de.securecloud.client.plist",
    "~/Library/Saved Application State/de.securecloud.client.savedState",
  ]
end
