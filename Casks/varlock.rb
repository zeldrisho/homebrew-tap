cask "varlock" do
  arch arm: "arm64", intel: "x64"
  os macos: "macos", linux: "linux"

  version "1.26.0"
  sha256 arm:          "76f668c4776f7481b3545cf6b148ae6f0643a75a2f54c12dfcc20175e0c0e849",
         intel:        "9ad4829fc96d24b02188879809248b01348839fefc44698857228714da164d05",
         arm64_linux:  "304f51828ba941c03d24efa77c4a4bcff0998237ba67a819f27996c32d5551cd",
         x86_64_linux: "8800bc47a14b7e4372295ff079b943ee73c5ff95da48be1b08afdcb9b6ceba03"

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
