cask "vite-plus" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.12.0"
  sha256 arm:          "a15046c30d09482b484e4faba4fe5e91eabc285e2a62351dff55ab10dad999a9",
         intel:        "563eb3599d5619d00cd2bc90ec76420857dbbad4efbec6fa7ca877aa89891008",
         arm64_linux:  "3c0cbc1ea8105ed47a0e06ce4d05113851a1775cf836286a0fb86f3c20947ff8",
         x86_64_linux: "ea1b6dd803acc9c4dc4cf61725f62935e926a60925d4f60ff1d77bdd058d4c4d"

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
