class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.23.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.23.0/pangolin-cli_linux_amd64"
      sha256 "f947176b6c8721928a45ccfb0152bacd3b4b75c6f212da0292efb7799947d87c"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.23.0/pangolin-cli_linux_arm64"
      sha256 "bb5930cad86bd840bec67597194b83c717c7e9c11dfe851ab16ab65adde64711"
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
