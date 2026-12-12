cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.10.0"
  sha256 arm:          "f62b267c3f5a47b5cf2c560f883b599f530be1729e5a33b4df4769e9b32b1f8f",
         intel:        "ef00212bb6347f81c9c0ab1fde4d07ba958ffb26078e07e6c6202ab1907fe4e6",
         arm64_linux:  "8a481b3a167f8442813e2263b1f6025a99480ac39b1d02f841b4627a8b2aaaba",
         x86_64_linux: "9d3ab63c88f9974b74526b206592f50b2ef6e5858a5016d174a0234b28a6bd82"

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
