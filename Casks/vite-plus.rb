cask "vite-plus" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.9.0"
  sha256 arm:          "3892f5095548a21a26baf25c5828e013905a81b3c69c48e8961434a717ed8978",
         intel:        "8db21c641cf5c2e6418dd945274b8940acdb8461d6cd92395d687eb97aff19fd",
         arm64_linux:  "3a310c1bef70d54da7b3f2ab281b3647ee1c0ffb0b455c121c6bf2e80cbf7f6e",
         x86_64_linux: "6de6fe854bd3b769d0326e7b2e24ae776aa8bc09f60479b1628a8832b1dcef9b"

  url "https://github.com/voidzero-dev/vite-plus/releases/download/v#{version}/vp-#{arch}-#{os}.tar.gz"
  name "Vite+"
  desc "Toolchain for web development"
  homepage "https://viteplus.dev/"

  binary "vp"
  binary "vp", target: "vpr"
  binary "vp", target: "vpx"

  zap trash: [
    "~/.cache/vite-plus",
    "~/.config/vite-plus",
    "~/.local/share/vite-plus",
    "~/.local/state/vite-plus",
  ]
end
