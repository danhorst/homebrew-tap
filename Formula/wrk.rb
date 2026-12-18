# typed: false
# frozen_string_literal: true

class Wrk < Formula
  desc "Jump to a git project and create or attach a tmux session"
  homepage "https://github.com/danhorst/wrk"
  url "https://github.com/danhorst/wrk/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "85f5a9b9755b0e025ad413ab95955ff258f660c97023b867baf8242ee6dcef9b"
  license "MIT"

  depends_on "fzf"
  depends_on "go" => :build if version >= "2.6.0"
  depends_on "jq" if version < "2.6.0"
  depends_on "tmux"
  depends_on "tree"

  def install
    if version >= "2.6.0"
      ldflags = %W[-X main.version=#{version} -X main.skillRoot=#{opt_libexec}/skills]
      system "go", "build", *std_go_args(ldflags: ldflags), "./cmd/wrk"
      doc.install "docs/beads.md"
      (libexec/"skills").install "skills/wrk-workspaces"
    else
      bin.install "wrk"
    end
  end

  test do
    assert_predicate bin/"wrk", :executable?
    if version >= "2.6.0"
      assert_path_exists libexec/"skills/wrk-workspaces/SKILL.md"
      assert_path_exists doc/"beads.md"
      system bin/"wrk", "skill", "check"
      system bin/"wrk", "beads", "--help"
      capabilities = JSON.parse(shell_output("#{bin}/wrk --capabilities --json"))
      assert_equal 1, capabilities.fetch("schema_version")
      assert_includes capabilities.fetch("operations"), "ensure"
      assert_equal false, capabilities.fetch("runtime_setup")
    end
  end
end
