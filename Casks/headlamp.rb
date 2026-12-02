cask "headlamp" do
  version "0.46.0"

  on_arm do
    sha256 "20294a2f1e92aa98c2a90aa0717b6b8e730ed55a0300c03db18c2f779ed7b564"

    url "https://github.com/kubernetes-sigs/headlamp/releases/download/v#{version}/Headlamp-#{version}-mac-arm64.dmg"
  end
  on_intel do
    sha256 "946c72185732295fefe48e52efdb210a029eaa3fc443813bc8cbbb81b05f87ac"

    url "https://github.com/kubernetes-sigs/headlamp/releases/download/v#{version}/Headlamp-#{version}-mac-x64.dmg"
  end

  name "Headlamp"
  desc "Kubernetes cluster management GUI"
  homepage "https://headlamp.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "Headlamp.app"

  uninstall quit: "com.microsoft.Headlamp"

  zap trash: [
    "~/Library/Application Support/Headlamp",
    "~/Library/Preferences/com.microsoft.Headlamp.plist",
    "~/Library/Saved Application State/com.microsoft.Headlamp.savedState",
  ]
end
