cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.12.0"
  sha256 arm:          "fbf4a8baf545d3f020c75f69bc4a4222ccad5c30a526c17d54716d7c7069f208",
         intel:        "9f80ba641a765dbc97279397f41b635e0a2888094fca70031c132852756e6bcb",
         arm64_linux:  "5c3c02ebf6df79153b7dba9642b57f42868e00bc6439f43c258b80bb6ac270b7",
         x86_64_linux: "993e539ef8b49a0b90e6ea2bf343521af1f340917e4bbeef66c30b71711a0966"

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
