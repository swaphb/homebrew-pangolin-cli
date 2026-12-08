class PangolinCli < Formula
  desc "Official command-line client for Pangolin"
  homepage "https://github.com/fosrl/cli"
  version "0.24.0"
  depends_on :linux

  on_linux do
    on_intel do
      url "https://github.com/fosrl/cli/releases/download/0.24.0/pangolin-cli_linux_amd64"
      sha256 "dfea0bf353c313d93ebed24bbd53711d2f88309783e9aff37530887860c4adcd"
    end

    on_arm do
      url "https://github.com/fosrl/cli/releases/download/0.24.0/pangolin-cli_linux_arm64"
      sha256 "b102deb348f9468b55698d10fceb5d0f6445b0c50784fe23b3640308096e2485"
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
