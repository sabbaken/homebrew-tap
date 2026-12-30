# Written by scripts/release.sh in https://github.com/sabbaken/dependa-warden.
# Edit packaging/dependa-warden.rb there, not the copy in the tap.
class DependaWarden < Formula
  desc "Audit and update dependencies across local Node.js projects"
  homepage "https://github.com/sabbaken/dependa-warden"
  url "https://github.com/sabbaken/dependa-warden/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "f072f4a3fe160b650f1b1272dfe5aefd5af797edbef53dafbb08d845228994d6"

  depends_on "pnpm@12" => :build
  depends_on "node@26"

  def install
    system "pnpm", "install", "--prod", "--frozen-lockfile", "--ignore-scripts",
           "--store-dir", buildpath/".pnpm-store"
    libexec.install "src", "package.json", "node_modules"
    # Names Homebrew's Node.js directly: an older one from nvm may come first in PATH.
    # PATH itself stays as it is, for the tools that an update runs in a project.
    (bin/"dependa-warden").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("node@26")}/node" "#{libexec}/src/cli.ts" "$@"
    SH
  end

  def caveats
    <<~EOS
      Open the app with:
        dependa-warden

      Updating dependencies also needs Claude Code (claude) and the GitHub CLI (gh),
      both signed in. Audits work without them.
    EOS
  end

  test do
    ENV["DEPENDA_WARDEN_HOME"] = testpath/"data"
    assert_equal version.to_s, shell_output("#{bin}/dependa-warden --version").strip
    assert_match "full-screen interface", shell_output("#{bin}/dependa-warden --help")
    system "git", "init", "shop"
    (testpath/"shop/package.json").write('{"name":"shop"}')
    system bin/"dependa-warden", "add", "shop"
    assert_match "shop", shell_output("#{bin}/dependa-warden list")
  end
end
