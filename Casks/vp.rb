cask "vp" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-gnu"

  version "1.8.0"
  sha256 arm:          "cc7dffc938d6fb91445e2a4c37825dc933ff3b1d7a480a9f17bf8b4f77357421",
         arm64_linux:  "21cc1ee922571b59dc9b8dedb2d0a0f7adaa8783354849d51f937043c7c9c948",
         x86_64_linux: "09c610b61f22f3a02bb38dae948d4ddcdada0c019ff96341b72894be576c6b03"

  on_macos do
    depends_on arch: :arm64

    postflight_steps do
      run "/usr/bin/xattr", args: ["-d", "com.apple.quarantine", "{{staged_path}}/vp"],
                           must_succeed: false, print_stderr: false
    end
  end

  url "https://github.com/voidzero-dev/vite-plus/releases/download/v#{version}/vp-#{arch}-#{os}.tar.gz"
  name "Vite+"
  desc "Toolchain for web development"
  homepage "https://viteplus.dev/"

  binary "vp"
  binary "vp", target: "vpr"
  binary "vp", target: "vpx"
end
