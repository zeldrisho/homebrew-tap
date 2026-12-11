cask "pi-coding-agent" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.9.1"
  sha256 arm:          "583b9dfb0c676e9737961d992ce5b16bf364d3650b7a313fca023d7cf0529339",
         intel:        "4dd2b4211572806b786c0b556cb7a43effd62b007d7235394df1afcc335cc91f",
         arm64_linux:  "b746a2f2b2f0bb1d6c6219ae370c23b91170b33652423d6f138fce703f00f225",
         x86_64_linux: "14ec898a01f6d0b7ab5a7ce4f91727a34f643ad4061bf1da33bdf3b9a0b242a0"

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
