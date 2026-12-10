cask "vite-plus" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.10.0"
  sha256 arm:          "d7f5b5981a1a31d95f6db20271a952b764e0283cacabdf60c8ff53e51df25031",
         intel:        "5f9d4d28cb73abaae2a995f47fcfa27415b5df0b582012b2e448bb4a5b0076b1",
         arm64_linux:  "00ea054093a3b72fb11635046ba3d52815699d23a2c61c236b214305f98dbae4",
         x86_64_linux: "5f7704753378a5b568e4cbb8eed7bbc825c946ed0e4ebb0938cf22710da64623"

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
