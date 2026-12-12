class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.24.3"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.24.3/pangolin-cli_linux_amd64"
      sha256 "7b048b3fb0d39a9b942ab5529a872820680a98c31374371c88972e0248b7f383"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.24.3/pangolin-cli_linux_arm64"
      sha256 "1a84d14e9d55c28f00e7338ba856affe7e79a5fb3766875ce60287b04d379c6e"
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
