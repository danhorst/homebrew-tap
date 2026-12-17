# typed: false
# frozen_string_literal: true

class Wrk < Formula
  desc "Jump to a git project and create or attach a tmux session"
  homepage "https://github.com/danhorst/wrk"
  url "https://github.com/danhorst/wrk/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "1bd8d27f08f2d3b36d75ec5894f8b1a5c6dbaad12107a82b5048e56d83a20426"
  license "MIT"

  depends_on "fzf"
  depends_on "jq"
  depends_on "ruby" if version >= "2.6.0"
  depends_on "tmux"
  depends_on "tree"

  def install
    if version >= "2.6.0"
      ruby = Formula["ruby"].opt_bin/"ruby"
      inreplace "wrk", 'WRK_RUBY="ruby"', "WRK_RUBY=\"#{ruby}\""
      inreplace "libexec/wrk_skill.rb", "SKILL_ROOT = nil", "SKILL_ROOT = \"#{opt_libexec}/skills\""
      libexec.install "libexec/wrk_workspaces.rb", "libexec/wrk_beads.rb", "libexec/wrk_skill.rb"
      doc.install "docs/beads.md"
      (libexec/"skills").install "skills/wrk-workspaces"
    end
    bin.install "wrk"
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
