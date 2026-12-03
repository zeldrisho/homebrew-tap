cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.8.0"
  sha256 arm:          "d5e34f47eea56ec0aad6ef1a3bebb7256dc33392cae5b642f51a35a8443604c4",
         intel:        "54f3bfabcac202c0787aa80e5948798e4d35afeed8e492dab8e11e1cad21eccb",
         arm64_linux:  "028f26cc2d025091b994193660d5dc08ad50a71b4ec14928661ae3c9ab6e2f9e",
         x86_64_linux: "acb943e33e71fe6f4db786f869724d3f43fa20dccac5d6b6b7e0d7461831a2f0"

  on_macos do
    depends_on macos: :ventura
  end

  url "https://github.com/earendil-works/pi/releases/download/v#{version}/pi-#{os}-#{arch}.tar.gz"
  name "Pi"
  desc "Terminal-based AI coding agent"
  homepage "https://pi.dev/"

  binary "pi/pi"

  zap trash: "~/.pi"
end
