class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.21.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.21.0/pangolin-cli_linux_amd64"
      sha256 "c34937dc21f6e447e1023b5e5f36fb2266c997c3866e979a7cead23b4a3736c6"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.21.0/pangolin-cli_linux_arm64"
      sha256 "4dc81fd11076593452d39c2ce77ad9ba4767115557a012da03aed7450bf23039"
    end
  end

  def install
    binary = Dir["pangolin-cli_linux_*"]
    odie "Expected exactly one Pangolin CLI binary" unless binary.one?

    bin.install binary.first => "pangolin"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pangolin version")
  end
end
