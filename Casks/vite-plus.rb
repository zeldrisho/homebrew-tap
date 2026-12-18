cask "vite-plus" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.11.1"
  sha256 arm:          "7013891a1acb31fbba40dd84931d327d824a07178844896337f3851791a5714a",
         intel:        "7aa9ac55693793ab6c012279ad73731bb874b7f6334d01254c51d29d69c09f0a",
         arm64_linux:  "1fb01f2cbe2d30948a0037240d11e7db620548472cb66db7b30e73f9b62c996f",
         x86_64_linux: "d183089aa17a2a26b8c68cd17abbb02ebbd3ac47e9b6aa75dca69cec234ccf4c"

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
