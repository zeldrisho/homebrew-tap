cask "pi-roam" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "1.10.0,202612211633"
  sha256 "2cdf2cf46eb96694ec51419f9534ada349438ea649ede76ee091a9e57dd31c22"

  channel_url = "https://dl.earendil.com/pi-roam/stable"
  files_url = "#{channel_url}/files"
  url "#{files_url}/pi-roam-#{version.csv.second}.tar.gz"
  name "Pi Roam"
  desc "Server and command-line interface for the Pi agent workspace"
  homepage "https://pi.dev/roam"

  livecheck do
    url "#{channel_url}/manifest.json"
    regex(/\A\d{12}\z/)
    strategy :json do |json, regex|
      build = json["build"]&.[](regex)
      commit = json["sha"]&.[](/\A[0-9a-f]{40}\z/)
      next if !build || !commit

      package_url = "https://raw.githubusercontent.com/earendil-works/pi/#{commit}/apps/roam/package.json"
      package = Homebrew::Livecheck::Strategy.page_content(package_url)[:content]
      next if package.blank?

      release = JSON.parse(package)["version"]&.[](/\A\d+(?:\.\d+){2}\z/)
      "#{release},#{build}" if release
    end
  end

  binary "bin/pi-roam"

  platform = "#{os}-#{arch}"
  node_sha256 = {
    "darwin-arm64" => "42f33f7c3db43bfa3ecfa3e9e00bfe797f5c53540da1ac74ed4311bc1f696c79",
    "darwin-x64"   => "8012dc6af48462c400126b5ff8372e9a4454f7aa5f201c34793ca6cc5bec5cc9",
    "linux-arm64"  => "8af50749802af8f85daf9e88fdbd0e219e5ea1ceb3421cddac8eb9a8c5c0a277",
    "linux-x64"    => "5d56a4356945d72d0279f4c3639103a393dd7d19750bddb0033239e29a54c8bf",
  }.fetch(platform)
  node_suffix = "-atomic-#{node_sha256[0, 24]}" if os == "linux"
  node_file = "node-v26.15.1-esbuild-0.28.2-#{platform}#{node_suffix}.tar.gz"

  # The server deploys the daemon that matches each SSH target, not just its own.
  pi_env_sha256 = {
    "darwin-arm64" => "682ea11d6e799d389d706edb47d33636fdc820f2334cc593247db7b533fc8458",
    "darwin-x64"   => "5a67de996022a608f9e6e4fdc2cc8348ea4682da6af1a00e18bc8857f29d091f",
    "linux-arm64"  => "3765ea2b809c84727bfda0be1ffa6889f84796537063ed48994096a83bbd596d",
    "linux-x64"    => "e2b0001a9c69326fdc62dcfbbf41bd8147928091185263be1d7495d945791b5b",
  }
  pi_env_version = "1.10.0-build.#{version.csv.second}"
  pi_env_archives = pi_env_sha256.transform_keys { |target| "pi-env-#{pi_env_version}-#{target}.tar.gz" }

  scratch = "runtime-downloads"
  archives = { node_file => node_sha256 }.merge(pi_env_archives)
  checksums = archives.map { |file, checksum| "#{checksum}  #{file}\n" }.join
  downloads = archives.keys.flat_map { |file| ["--output", file, "#{files_url}/#{file}"] }

  runtime_steps = Homebrew::InstallSteps::DSL.build(default_base: :staged_path) do
    mkdir_p scratch
    run "/usr/bin/curl",
        args: ["--disable", "--fail", "--fail-early", "--silent", "--show-error", "--location",
               "--proto", "=https", "--proto-redir", "=https", "--retry", "3", *downloads],
        chdir: scratch, writable_paths: [scratch], network_access: true

    write_file "#{scratch}/SHA256SUMS", checksums
    on_macos do
      run "/usr/bin/shasum", args: ["-a", "256", "-c", "SHA256SUMS"], chdir: scratch
    end
    on_linux do
      run "/usr/bin/sha256sum", args: ["-c", "SHA256SUMS"], chdir: scratch
    end

    mkdir_p "node"
    run "/usr/bin/tar", args: ["-xzf", "#{scratch}/#{node_file}", "-C", "node"],
                        chdir: ".", writable_paths: ["node"]
    mkdir_p "pi-env"
    pi_env_archives.each_key do |file|
      run "/usr/bin/tar", args: ["-xzf", "#{scratch}/#{file}", "-C", "pi-env"],
                          chdir: ".", writable_paths: ["pi-env"]
    end
    remove scratch, recursive: true
  end
  preflight_steps steps: runtime_steps
end
