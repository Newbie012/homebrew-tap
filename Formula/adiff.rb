class Adiff < Formula
  desc "Review agent work in a git worktree and hand the comments back to the agent"
  homepage "https://github.com/Newbie012/agent-diff"
  url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.242/adiff-darwin-arm64.tar.gz"
  version "0.1.0-alpha.242"
  sha256 "d069fbf9eb5786fd56313112b01d9b2eb0b00042093d01652b3b189fc9c6c23e"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "node"

  resource "page" do
    url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.242/adiff-page.tar.gz"
    sha256 "1fed1f3621a5eedc2cea14e69ddce252c3a01ba34bd393913546f2d038618034"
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
