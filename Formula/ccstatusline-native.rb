class CcstatuslineNative < Formula
  desc "Fast native renderer for ccstatusline configurations"
  homepage "https://github.com/zhyu/ccstatusline-native"
  url "https://github.com/zhyu/homebrew-tap/releases/download/ccstatusline-native-nightly-873839213/ccstatusline-native-macos-arm64.tar.gz"
  version "0.3.0-nightly.20261213090045.873839213"
  sha256 "82710d9faf4c7e42ac8bf76fcf9456efb16a760ddb570e2aeea2988b1560714a"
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
