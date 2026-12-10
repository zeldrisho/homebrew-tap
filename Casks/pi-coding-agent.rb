cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.9.0"
  sha256 arm:          "44f7e12c56ab2e444014dfc1ac5356be074f035d581da2b308514216aa2d38b9",
         intel:        "e19cb8c6e05d7278af059d715027355962b886bea9d56b5f828a77d8df7a04b5",
         arm64_linux:  "e3608e828dacdfaf0e02f5fece102ce71a11659027f2c8c902818684de1e27ad",
         x86_64_linux: "fd0226bf0c1d11de33d7915d61fabc06f06c0549e9a5f2d4d936636a0293e842"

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
