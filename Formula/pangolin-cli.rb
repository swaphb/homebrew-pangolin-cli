class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.24.2"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.24.2/pangolin-cli_linux_amd64"
      sha256 "725858fc9365d0e2a8ba539a40a267927d45f9b4bdbd5d8e4c46f16c451af8de"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.24.2/pangolin-cli_linux_arm64"
      sha256 "891905a03b618677fef79ec8a829332d5f96a0d65a67b1e3a32a67435099a084"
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
