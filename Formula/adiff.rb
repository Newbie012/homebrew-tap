class Adiff < Formula
  desc "Review agent work in a git worktree and hand the comments back to the agent"
  homepage "https://github.com/Newbie012/agent-diff"
  url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.228/adiff-darwin-arm64.tar.gz"
  version "0.1.0-alpha.228"
  sha256 "2a0d15a8a7315fc15bea9101fc37e02f7e393ffa70a202e87d9908b530bdc336"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "node"

  resource "page" do
    url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.228/adiff-page.tar.gz"
    sha256 "c6cc6470b724e25381b66320590044af8db7df45cb468101b2cddbf9adc9d2fa"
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
