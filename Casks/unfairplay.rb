cask "unfairplay" do
  arch arm: "arm64", intel: "amd64"
  os macos: "darwin", linux: "linux"

  version "0.4.0"
  sha256 arm:          "98e7df0dfcc07f984bddf8afac7a260b8dbbf96646de529461c78d17d0d4bd51",
         arm64_linux:  "f0a645042c5ece142ec4d88afd3c2fd3c239f3c471693696f2829021ef4d08bc",
         x86_64_linux: "9f842e6553f38a218968e09776a17cf00d30ff07e7feaef8186e143fa121f024"

  on_macos do
    depends_on arch: :arm64

    zap trash: "~/Library/Application Support/unfairplay"
  end
  on_linux do
    zap trash: "~/.config/unfairplay"
  end

  url "https://github.com/DrWhax/unfairplay/releases/download/v#{version}/unfairplay-v#{version}-#{os}-#{arch}.tar.gz"
  name "UnfairPlay"
  desc "Decrypt personalised iOS IPAs with a FairPlay enrolment model"
  homepage "https://github.com/DrWhax/unfairplay"

  binary "unfairplay-v#{version}-#{os}-#{arch}/unfairplay"
  generate_completions_from_executable "unfairplay", "completion"
end
