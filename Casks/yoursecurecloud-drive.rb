cask "yoursecurecloud-drive" do
  version "3.0.24"
  sha256 :no_check

  url "https://www.yoursecurecloud.de/client/latest/ysc_drive_client_latest.pkg"
  name "YourSecureCloud Drive"
  desc "Virtual drive client for YourSecureCloud (SeaDrive-based)"
  homepage "https://www.securecloud.de/"

  livecheck do
    url "https://www.securecloud.de/download"
    regex(%r{ysc_drive_client_latest\.pkg"[^>]*>.*?</a>\s*<div[^>]*>\s*Version\s+(\d+(?:\.\d+)+)}im)
  end

  conflicts_with cask: "seadrive"
  depends_on :macos

  pkg "ysc_drive_client_latest.pkg"

  uninstall launchctl:  "com.seafile.seadrive.helper",
            quit:       [
              "com.seafile.seadrive",
              "com.seafile.seadrive.fprovider",
            ],
            login_item: "SeaDrive",
            pkgutil:    "com.seafile.SeaDrive",
            delete:     "/Applications/SeaDrive.app"

  zap trash: [
    "~/.seadrive",
    "~/Library/Application Scripts/*.com.seafile.seadrive",
    "~/Library/Application Scripts/com.seafile.seadrive.findersync",
    "~/Library/Application Scripts/com.seafile.seadrive.fprovider",
    "~/Library/Containers/com.seafile.seadrive.findersync",
    "~/Library/Containers/com.seafile.seadrive.fprovider",
    "~/Library/Group Containers/*.com.seafile.seadrive",
    "~/Library/Group Containers/com.seafile.seadrive.findersync",
    "~/SeaDrive",
  ]
end
