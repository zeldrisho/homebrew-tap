cask "smapi" do
  os macos: "macOS", linux: "linux"

  version "4.5.2"
  sha256 "dd01ddca7b566bfe0d3b3d2d03833496abc56c53da976241f2ab443f5484acc4"

  on_macos do
    caveats do
      requires_rosetta
    end
  end
  on_linux do
    depends_on arch: :x86_64
  end

  url "https://github.com/Pathoschild/SMAPI/releases/download/#{version}/SMAPI-#{version}-installer.zip"
  name "SMAPI"
  desc "Mod loader for Stardew Valley"
  homepage "https://smapi.io/"

  binary "SMAPI #{version} installer/internal/#{os}/SMAPI.Installer", target: "smapi"
end
