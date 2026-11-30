cask "kotlin-toolchain" do
  version "0.14.1"
  sha256 "91d116a4ab534cb3b45ad505cf1c072c328703ab69a4880d8daa8b744cca594c"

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
