class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.25.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.25.0/pangolin-cli_linux_amd64"
      sha256 "e83382e3ed76cc703ed76d71670c22dca67b8b50c3672ee63c04d4a8cee4d7ce"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.25.0/pangolin-cli_linux_arm64"
      sha256 "bea7bea9ff99d103a38c0f56234dfd244ba87a43df05dd877cc9eec7e973a6fa"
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
