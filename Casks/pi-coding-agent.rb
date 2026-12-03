cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.7.0"
  sha256 arm:          "ff95a9ae160a55bb0417b35031a86c3fa52b39216999fba540b53568f2efc6eb",
         intel:        "427d03ed20d14ddeddbe610f56cc7a493f5880f5800e0ecae174284a0a9c4691",
         arm64_linux:  "cd209cfc90fb94fb4b00ccd785a8d64a4a154f924e52f88febeb6cf36d5c9a24",
         x86_64_linux: "42f7ed67e83f727fe51dd2746d50dc45c7d1784159a9518296a282402ac68f4a"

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
