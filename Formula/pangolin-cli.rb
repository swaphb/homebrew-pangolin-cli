class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.20.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.20.0/pangolin-cli_linux_amd64"
      sha256 "2af7c8263871ebabde51b2e5b95249085b8827dde3f27c940509ce3fa74d471e"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.20.0/pangolin-cli_linux_arm64"
      sha256 "4eda576506895a9b271377759fe416e00bdcf815cd5bd9056ea67dc38265705d"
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
