cask "agent-browser" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.45.0"
  sha256 arm:          "bdd665cddefcc61488e0ffe383d7aee33d47b7a6b5b36dc75ae10d1e827826f7",
         intel:        "4696167af4c90394c1cd1da78d461f39bd074d3e0d686ac57cf67b29e28b2171",
         arm64_linux:  "dcdab91ae7ce8ee3bd6a189e3e5ce41b8f713e4b07c25cb18506b984960cd224",
         x86_64_linux: "5eff2baaabb337ec728e4571ccfb228ad1fb6babce529fcaf7a6062fcdec6087"

  url "https://github.com/vercel-labs/agent-browser/releases/download/v#{version}/agent-browser-#{os}-#{arch}"
  name "agent-browser"
  desc "Browser automation CLI for AI agents"
  homepage "https://agent-browser.dev/"

  container type: :naked

  binary "agent-browser-#{os}-#{arch}", target: "agent-browser"

  zap trash: "~/.agent-browser"
end
