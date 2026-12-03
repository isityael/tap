# typed: false
# frozen_string_literal: true

class AppleMailMcp < Formula
  desc "MCP server for Apple Mail"
  homepage "https://git.m0sh1.cc/isityael/apple-mail-mcp"
  url "https://git.m0sh1.cc/isityael/apple-mail-mcp/archive/v2.7.6.tar.gz"
  sha256 "f561b31018f00537d9b515ad2a04b347d817cf2a4f2c9c4da81cf722917273d7"
  license "MIT"
  revision 1

  livecheck do
    url "https://git.m0sh1.cc/isityael/apple-mail-mcp.git"
    regex(/^v(2(?:\.\d+){2})$/i)
  end

  depends_on :macos
  depends_on "python@3.14"
  depends_on "uv"

  def install
    libexec.install "apple_mail_mcp", "apple_mail_mcp.py", "pyproject.toml", "README.md", "uv.lock"

    # Create wrapper script in bin
    (bin/"apple-mail-mcp").write <<~EOS
      #!/bin/bash
      set -e
      cache_dir="${XDG_CACHE_HOME:-$HOME/Library/Caches}"
      export UV_PROJECT_ENVIRONMENT="${UV_PROJECT_ENVIRONMENT:-$cache_dir/apple-mail-mcp/#{version}}"
      if [ "${APPLE_MAIL_MCP_READ_ONLY:-}" = "true" ]; then
        set -- --read-only "$@"
      fi
      exec "#{formula_opt_bin("uv")}/uv" run --project "#{libexec}" --locked --no-dev \
        --python "#{formula_opt_bin("python@3.14")}/python3.14" \
        python "#{libexec}/apple_mail_mcp.py" "$@"
    EOS
    (bin/"apple-mail-mcp").chmod 0755
  end

  def caveats
    <<~EOS
      Apple Mail MCP requires macOS with Apple Mail configured.

      To use with Claude Desktop, add to your MCP config:
        {
          "apple-mail-mcp": {
            "command": "#{opt_bin}/apple-mail-mcp"
          }
        }

      To use with Claude Code:
        claude mcp add apple-mail-mcp #{opt_bin}/apple-mail-mcp

      On first run, macOS will prompt for Mail.app access permissions.
    EOS
  end

  test do
    assert_predicate bin/"apple-mail-mcp", :executable?
    assert_path_exists libexec/"uv.lock"
    assert_match "--read-only", shell_output("#{bin}/apple-mail-mcp --help")
  end
end
