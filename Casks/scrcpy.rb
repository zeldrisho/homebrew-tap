cask "scrcpy" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "macos", linux: "linux"

  version "5.2"
  sha256 arm:          "d17e8898825532316eb8b15fb1cd2a2c23059d621b1d5ff5918469c7b2ecf454",
         intel:        "52abe47b42f851d0514c123fee6973e7973603a4f9fa61edadc77aac710daecc",
         x86_64_linux: "b5a13b73dd82d39dd2816b68e28c2f1ef8944d116b29b21b7f0ffd4cda174a9d"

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
