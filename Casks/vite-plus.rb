cask "vite-plus" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.11.0"
  sha256 arm:          "ac38f5af4dc689b4a50f387616e30c1d30196a058c70f0e458e84f1c87a8222b",
         intel:        "606cd3b75328eba4b85704332250c40100d45a58b6390f37500e075f0fca3848",
         arm64_linux:  "36dd88c858712d71a8daaf5ce4fde229f2d61438b8dd37ce7e4830d3705863c7",
         x86_64_linux: "3f5cd63a182649a181172f7cce01f5a217cd7e6552b1cc3d6e746519b239df60"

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
