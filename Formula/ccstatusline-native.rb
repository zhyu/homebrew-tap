class CcstatuslineNative < Formula
  desc "Fast native renderer for ccstatusline configurations"
  homepage "https://github.com/zhyu/ccstatusline-native"
  url "https://github.com/zhyu/homebrew-tap/releases/download/ccstatusline-native-nightly-874139556/ccstatusline-native-macos-arm64.tar.gz"
  version "0.3.0-nightly.20261213103107.874139556"
  sha256 "f42e3cb1bb2af597ebf5b8a87700bb21ebb6e8eca8c29038b7e08216ce80566c"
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
