class Opensysml < Formula
  desc "SysML v2 toolchain: interactive REPL, language server and MCP server"
  homepage "https://github.com/Open-MBEE/OpenSysML"
  license "Apache-2.0"

  # z3 makes the experimental %check/%explain solver path work out of the box;
  # the solver stays optional at runtime, discovered on PATH or via OPENSYSML_SMT.
  depends_on "z3"

  on_macos do
    on_arm do
      url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/opensysml-darwin-arm64.tar.gz"
      sha256 "5830b25e3a40df2a22d23990a8392b1a84bc47e43ec76d99dacd95f910352074"
      resource "sysml-mcp" do
        url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/sysml-mcp-darwin-arm64.tar.gz"
        sha256 "2335834e1137767b4ba7e502bab1a691249faa46706add6a56335b8021292ecf"
      end
    end
    on_intel do
      url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/opensysml-darwin-amd64.tar.gz"
      sha256 "4d61cb96696558a2ec306b6411d27c1214aa248eabe96f1d3c3ebf30a73e3550"
      resource "sysml-mcp" do
        url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/sysml-mcp-darwin-amd64.tar.gz"
        sha256 "a47b0d42102654a16d63e654e92913b2227c93a719bfdfb7696fe6b21da1c91d"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/opensysml-linux-arm64.tar.gz"
      sha256 "6bdd3941c7b4a51d8b674845920a7d0bb0cdb06db164ab2081a6b570535d660e"
      resource "sysml-mcp" do
        url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/sysml-mcp-linux-arm64.tar.gz"
        sha256 "6a7c76b7f4c080e8c96b5f3ac089d80f55a82608605998c9cdf8216b4463deb5"
      end
    end
    on_intel do
      url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/opensysml-linux-amd64.tar.gz"
      sha256 "d7042ec89002c08e1b8103dcd0092f5d9040a882c1255091ed46f30fa7dfa45c"
      resource "sysml-mcp" do
        url "https://github.com/Open-MBEE/OpenSysML/releases/download/v0.13.0/sysml-mcp-linux-amd64.tar.gz"
        sha256 "fb4f14efb6b8a15b9c6395c02ac2970975c4694307d5b17bad7a0b34739bf3f6"
      end
    end
  end

  def install
    bin.install "sysml", "sysml-lsp"
    man1.install Dir["share/man/man1/*.1"]
    # sysml-mcp is released as its own archive, with its manual page, apart
    # from the bundle.
    resource("sysml-mcp").stage do
      bin.install "sysml-mcp"
      man1.install "share/man/man1/sysml-mcp.1"
    end
  end

  test do
    # Release binaries embed the tag (e.g. "sysml v0.0.4") via ldflags; `version`
    # is that tag without the leading "v", scanned from the URL.
    assert_match version.to_s, shell_output("#{bin}/sysml --version")
    assert_match version.to_s, shell_output("#{bin}/sysml-lsp --version")
    assert_match version.to_s, shell_output("#{bin}/sysml-mcp --version")

    # The MCP server writes a host's configuration naming its own installed path.
    assert_match "#{bin}/sysml-mcp", shell_output("#{bin}/sysml-mcp -print-config opencode")
    assert_path_exists man1/"sysml-mcp.1"

    # The manual pages ship in the bundle archive, so `man sysml` works.
    assert_path_exists man1/"sysml.1"

    # Evaluate an expression non-interactively: exercises lexer, parser, and runtime.
    assert_match "= 8", shell_output("#{bin}/sysml -e '5 + 3'")

    # The z3 dependency is the solver %check/%explain discover on PATH: it must
    # be there and answer SMT-LIB2 on standard input.
    assert_match "sat", pipe_output("z3 -smt2 -in", "(declare-const x Int)\n(assert (> x 5))\n(check-sat)\n", 0)
  end
end
