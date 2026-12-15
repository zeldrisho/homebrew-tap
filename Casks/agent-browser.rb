cask "agent-browser" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "0.45.1"
  sha256 arm:          "2d066f18d715ef7e89eb5bd4026cd2a266e9532c9e1dcd07fe018bdf87183fc7",
         intel:        "8bedfd15ffc822f171ea835272d2afb0524489ecbf1204ea4d52d8c8dcf17e7b",
         arm64_linux:  "dfb777dc8730ed24ddbb9f832265307d3027c302660a04bd6c83f60fc7dc78c3",
         x86_64_linux: "02a8212b11c45807eea77cee4dd3cd394f5b7574106d3b7f9d289fc23b934603"

  url "https://github.com/vercel-labs/agent-browser/releases/download/v#{version}/agent-browser-#{os}-#{arch}"
  name "agent-browser"
  desc "Browser automation CLI for AI agents"
  homepage "https://agent-browser.dev/"

  container type: :naked

  binary "agent-browser-#{os}-#{arch}", target: "agent-browser"

  zap trash: "~/.agent-browser"
end
