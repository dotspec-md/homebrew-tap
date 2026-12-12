class Dotspec < Formula
  desc "Write, check, and build software requirements in Markdown"
  homepage "https://github.com/dotspec-md/dotspec"
  url "https://github.com/dotspec-md/dotspec.git", tag: "v0.1.0-alpha.6", revision: "cf00f329585932b344ad4a4e9c0d0a5058031410"
  version "0.1.0-alpha.6"
  license "MIT"
  head "https://github.com/dotspec-md/dotspec.git", branch: "main"

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    revision = Utils.safe_popen_read("git", "rev-parse", "HEAD").strip
    release_version = build.head? ? "dev" : version.to_s
    ldflags = %W[
      -s -w
      -X github.com/dotspec-md/dotspec/internal/cli.distribution=homebrew
      -X github.com/dotspec-md/dotspec/internal/cli.version=#{release_version}
      -X github.com/dotspec-md/dotspec/internal/cli.commit=#{revision}
    ]
    system "go", "build", *std_go_args(ldflags:), "."
    (man1/"dotspec.1").write Utils.safe_popen_read("go", "run", "./scripts/generate-man")
  end

  test do
    assert_match "dotspec ", shell_output("#{bin}/dotspec --version")
    assert_match "Jobs to be done", shell_output("#{bin}/dotspec docs job")
    system bin/"dotspec", "init", "Homebrew test"
    system bin/"dotspec", "build"
    system bin/"dotspec", "check"
  end
end
