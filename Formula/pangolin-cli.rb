class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.22.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.22.0/pangolin-cli_linux_amd64"
      sha256 "882b09745cd53b3cb953242ed3a74d1517a21f40fb530a86befc45fe0bebfa77"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.22.0/pangolin-cli_linux_arm64"
      sha256 "d3f9de117c52dc36ea6130d2e1d0ff5a325d81c4b22b4e2cf1a29f4d3b335209"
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
