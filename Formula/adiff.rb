class Adiff < Formula
  desc "Review agent work in a git worktree and hand the comments back to the agent"
  homepage "https://github.com/Newbie012/agent-diff"
  url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.226/adiff-darwin-arm64.tar.gz"
  version "0.1.0-alpha.226"
  sha256 "00f9cb8a7adb6b19b9d69d5eddc0787b7d931ac67e76d69bd063b75b48514d3b"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "node"

  resource "page" do
    url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.226/adiff-page.tar.gz"
    sha256 "09f73d2f7459dd8ace7bb99784f536459ce04720e1b7a46c7f141e31db3aebba"
  end

  def install
    bin.install Dir["adiff-*"].first => "adiff"
    (libexec/"web").install resource("page")
  end

  test do
    require "json"

    assert_path_exists libexec/"web/server/index.mjs"

    catalog = JSON.parse(shell_output("#{bin}/adiff describe"))
    assert catalog["ok"]
    names = catalog["commands"].map { |command| command["name"] }
    assert_includes names, "review open"

    system "git", "init", "--initial-branch=main", testpath/"repo"
    (testpath/"repo/README.md").write "hello\n"
    system "git", "-C", testpath/"repo", "add", "README.md"
    system "git", "-C", testpath/"repo", "-c", "user.name=brew",
           "-c", "user.email=brew@example.com", "commit", "-m", "first"

    branches = JSON.parse(shell_output("#{bin}/adiff branch list --repo #{testpath}/repo"))
    assert branches["ok"]
    assert_kind_of Array, branches["branches"]
  end
end
