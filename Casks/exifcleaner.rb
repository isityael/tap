cask "exifcleaner" do
  version "4.8.0"

  on_arm do
    sha256 "6a44065d6ce07e24e2d7ed31a8285fcbc6e557a694d054671b9d1839270d5555"

    url "https://github.com/szTheory/exifcleaner/releases/download/v#{version}/ExifCleaner-#{version}-arm64.dmg"
  end
  on_intel do
    sha256 "dd84a7c7b4e21e179b3a7871f586663da3dc9e04a53a4eebd42a2f7c25a6511a"

    url "https://github.com/szTheory/exifcleaner/releases/download/v#{version}/ExifCleaner-#{version}.dmg"
  end

  name "ExifCleaner"
  desc "GUI to remove metadata from images, videos, and PDFs"
  homepage "https://exifcleaner.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "ExifCleaner.app"

  uninstall quit: "com.exifcleaner"

  zap trash: [
    "~/Library/Application Support/ExifCleaner",
    "~/Library/Preferences/com.exifcleaner.plist",
    "~/Library/Saved Application State/com.exifcleaner.savedState",
  ]

  caveats "The upstream app is ad hoc signed. macOS may ask you to approve it on first launch."
end
