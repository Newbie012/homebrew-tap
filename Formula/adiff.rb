class Adiff < Formula
  desc "Review agent work in a git worktree and hand the comments back to the agent"
  homepage "https://github.com/Newbie012/agent-diff"
  url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.238/adiff-darwin-arm64.tar.gz"
  version "0.1.0-alpha.238"
  sha256 "2e73603e13c5fb2135c50c3720edf76fc92d33a3ff3c2903a8dd2573212e546a"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "node"

  resource "page" do
    url "https://github.com/Newbie012/agent-diff/releases/download/v0.1.0-alpha.238/adiff-page.tar.gz"
    sha256 "52931648a3818ce13cdd85eaea9ad422a634ada149e7bd935a6eb50e55f3ddc2"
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
