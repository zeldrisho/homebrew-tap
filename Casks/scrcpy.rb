cask "scrcpy" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "5.0.1"
  sha256 arm:          "33611e51977a8289e2e124b220f727895181ef2eb9060e0987a4dc2db9cf0d6b",
         intel:        "31a5467a9e907f162b093267cbbab1276b15c6e709c2ea8159566a8d165beb50",
         x86_64_linux: "9f969d30cc574816077edecda65719c1c70b0aee1df1ba5fa00779ac07b8fd6e"

  on_linux do
    depends_on arch: :x86_64
  end

  url "https://github.com/Genymobile/scrcpy/releases/download/v#{version}/scrcpy-#{os}-#{arch}-v#{version}.tar.gz"
  name "scrcpy"
  desc "Display and control Android devices"
  homepage "https://github.com/Genymobile/scrcpy"

  binary "scrcpy-#{os}-#{arch}-v#{version}/scrcpy"
  manpage "scrcpy-#{os}-#{arch}-v#{version}/scrcpy.1"
end
