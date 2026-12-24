cask "herdr-core" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "0.1.23"
  sha256 arm:          "42627cb9328d181b80aaa82f64e4f404fd7df12f9f8c723269d7208d5ea76d09",
         intel:        "e0fb56a1ed6209bfff082ad78344e2b5847fbe3122db55df355d5bbb4c2a8e33",
         arm64_linux:  "7ea2d4a3ed1d5b8b93331f72666aabf6e219dc73c1791a84ab4ff4a6ef93483d",
         x86_64_linux: "c2779a183d8dae5183e08a3492b7fcb24e95d5da26386428365a884a9c02066d"

  on_macos do
    app "Herdr Core.app"
    binary "#{appdir}/Herdr Core.app/Contents/MacOS/herdr-core"
    binary "#{appdir}/Herdr Core.app/Contents/MacOS/herdr-core", target: "hc"
  end
  on_linux do
    binary "herdr-core"
    binary "herdr-core", target: "hc"
  end

  url "https://releases.herdr.dev/core/#{version}/herdr-core-#{os}-#{arch}.tar.gz"
  name "Herdr Core"
  desc "Terminal runtime for coding agents"
  homepage "https://herdr.dev/core/"

  livecheck do
    url "https://releases.herdr.dev/core/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true

  zap trash: [
    "~/.config/herdr-core",
    "~/.local/share/herdr-core",
    "~/.local/state/herdr-core",
  ]
end
