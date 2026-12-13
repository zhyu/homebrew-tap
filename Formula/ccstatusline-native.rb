class CcstatuslineNative < Formula
  desc "Fast native renderer for ccstatusline configurations"
  homepage "https://github.com/zhyu/ccstatusline-native"
  url "https://github.com/zhyu/homebrew-tap/releases/download/ccstatusline-native-nightly-874588736/ccstatusline-native-macos-arm64.tar.gz"
  version "0.3.0-nightly.20261213124526.874588736"
  sha256 "249a0c644b09b0ac3d5143d97c6651d5e53e8c2a698c2a2e04927d328758da3c"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "ccstatusline-native"
  end

  test do
    assert_match "ccstatusline-native", shell_output("#{bin}/ccstatusline-native --version")
  end
end
