cask "varlock" do
  arch arm: "arm64", intel: "x64"
  os macos: "macos", linux: "linux"

  version "1.25.0"
  sha256 arm:          "7d75d56356537f12f7d52bc5f0a4318936e6d1699df3bc9c733825ad9de00d19",
         intel:        "20c0615bf813b9fd546d4b846805d4b27c4175a092ad1d6e728e63c344b01791",
         arm64_linux:  "900dfc310a8d94023bc74bfe034903fe5580ac69809740e5baf03b96998d9d71",
         x86_64_linux: "46c8bc6bce98878afe70ec3bfe16c8b56cd48a41687ea5418c8ec88844c0d073"

  url "https://github.com/dmno-dev/varlock/releases/download/varlock@#{version}/varlock-#{os}-#{arch}.tar.gz"
  name "Varlock"
  desc "Load and validate environment variables from .env files"
  homepage "https://varlock.dev/"

  livecheck do
    url :url
    regex(/^varlock@v?(\d+(?:\.\d+)+)$/i)
  end

  binary "varlock"
  generate_completions_from_executable "varlock", "complete"

  zap trash: "~/.config/varlock"
end
