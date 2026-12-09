class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.24.1"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.24.1/pangolin-cli_linux_amd64"
      sha256 "1d667375cb9dae3ca61d3597ddc22ae16dc38e858645dd64780bd57849874f85"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.24.1/pangolin-cli_linux_arm64"
      sha256 "5c9721a55f2471e39912fea1df87c16699c463552b68d1a3fc13e3000ce4a88d"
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
