cask "betterdiscord" do
  version "2.0.0"
  sha256 "7acd4d8d1408ec2100de7de2a2c19103874e127f9e995bcb46fa06dc809fc5fd"

  url "https://github.com/BetterDiscord/Installer/releases/download/v#{version}/BetterDiscord-Installer-Mac.zip"
  name "BetterDiscord"
  desc "Installer for BetterDiscord"
  homepage "https://betterdiscord.app/"

  # Keep tracking upstream releases
  livecheck do
    url :url
    strategy :github_latest
  end

  conflicts_with cask: "betterdiscord-installer"
  depends_on macos: :monterey

  app "BetterDiscord Installer.app"

  preflight_steps do
    run "/bin/sh", args: ["-c", <<~SH]
      for app in "/Applications/Discord.app" "/Applications/Discord PTB.app" "/Applications/Discord Canary.app" \
                 "$HOME/Applications/Discord.app" "$HOME/Applications/Discord PTB.app" \
                 "$HOME/Applications/Discord Canary.app"; do
        [ ! -e "$app" ] || exit 0
      done
      echo "No Discord installation found (Stable/PTB/Canary)." >&2
      echo "Install one before running BetterDiscord Installer." >&2
      exit 1
    SH
  end

  uninstall quit: [
    "com.hnc.Discord",
    "com.hnc.DiscordCanary",
    "com.hnc.DiscordPTB",
  ]

  zap trash: [
    "~/Library/Application Support/BetterDiscord Installer",
    "~/Library/Application Support/BetterDiscord",
    "~/Library/Preferences/app.betterdiscord.installer.plist",
    "~/Library/Saved Application State/app.betterdiscord.installer.savedState",
  ]

  caveats do
    <<~EOS
      Supports Discord Stable, PTB and Canary. Ensure at least one of these is installed; the installer will detect installed editions.
      This app may fail Gatekeeper checks (unsigned/not notarized).
    EOS
  end
end
