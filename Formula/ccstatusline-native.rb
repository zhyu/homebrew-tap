class CcstatuslineNative < Formula
  desc "Fast native renderer for ccstatusline configurations"
  homepage "https://github.com/zhyu/ccstatusline-native"
  url "https://github.com/zhyu/homebrew-tap/releases/download/ccstatusline-native-nightly-873689162/ccstatusline-native-macos-arm64.tar.gz"
  version "0.3.0-nightly.20261213081059.873689162"
  sha256 "4d0503d7e287a352633f3ba5e82aa15fab6b88f2ff0a99cfa549f719fa9061e7"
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
