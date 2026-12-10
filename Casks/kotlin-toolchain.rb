cask "kotlin-toolchain" do
  version "0.15.0"
  sha256 "b99647a39578d20ba932cc53d19523ee0a398bb9333f0faa4906c00fb58ef136"

  on_macos do
    zap trash: "~/Library/Caches/JetBrains/Kotlin/cli"
  end
  on_linux do
    zap trash: "~/.cache/JetBrains/Kotlin/cli"
  end

  url "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/#{version}/kotlin-cli-#{version}-wrapper"
  name "Kotlin Toolchain"
  desc "Command-line tool for building, testing and publishing Kotlin projects"
  homepage "https://kotlin-toolchain.org/"

  livecheck do
    url "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/maven-metadata.xml"
    regex(/\A\d+(?:\.\d+){2}\z/)
    strategy :xml do |xml, regex|
      xml.get_elements("/metadata/versioning/versions/version").map(&:text).grep(regex)
    end
  end

  container type: :naked

  binary "kotlin-cli-#{version}-wrapper", target: "kotlin"
end
