cask "scrcpy" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "5.1"
  sha256 arm:          "7b7a3323ab4936bcfee60b4312c58406a8367339f528f5d3a0b871798a8eaa26",
         intel:        "54a6b3184c72d6fb1a0dda7cb1f38cc6c83ea76f1d8d5ff221fe1a6870a2af93",
         x86_64_linux: "2baf9aa7ce484f23fea9acde48dc9d339a271c04ba36df301a6741ffa96e769e"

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
