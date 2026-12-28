class Roused < Formula
  desc "Activation reverse proxy for macOS LaunchAgents"
  homepage "https://github.com/zhyu/roused"
  url "https://github.com/zhyu/homebrew-tap/releases/download/roused-nightly-956703961/roused-macos-arm64.tar.gz"
  version "0.1.0-nightly.20261228063615.956703961"
  sha256 "0783c3c3c0a645df3d39f8c81e2c329cabf1c482a10df9dc54d3c61abf8dc5a5"

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "roused"

    generated_config = buildpath/"roused.toml"
    system bin/"roused", "init-config", generated_config
    # Preserve an operator-edited configuration across upgrades.
    pkgetc.install generated_config unless (pkgetc/"roused.toml").exist?

    # Keep the previous version when it can no longer read that configuration.
    system bin/"roused", "check-config", pkgetc/"roused.toml"

    (var/"log/roused").mkpath
  end

  def caveats
    <<~EOS
      Edit the starter configuration before starting Roused:
        #{pkgetc}/roused.toml

      Validate it, then install Roused as a LaunchDaemon that starts at boot
      and runs as your user:
        roused check-config #{pkgetc}/roused.toml
        sudo #{opt_bin}/roused service install \\
          --config #{pkgetc}/roused.toml \\
          --log-dir #{var}/log/roused \\
          --program #{opt_bin}/roused

      Homebrew does not manage this service; do not use `brew services`.

      The existing configuration is preserved across upgrades, but an invalid
      configuration blocks an upgrade until it is corrected. Upgrading does not
      restart Roused. After each upgrade, run:
        #{opt_bin}/roused service restart

      Before uninstalling this formula, remove the service:
        sudo #{opt_bin}/roused service uninstall

      Logs are written under:
        #{var}/log/roused
    EOS
  end

  test do
    assert_match(/^roused \d+\.\d+\.\d+$/, shell_output("#{bin}/roused --version").strip)

    generated_config = testpath/"roused.toml"
    system bin/"roused", "init-config", generated_config
    system bin/"roused", "check-config", generated_config
    assert_match "LaunchDaemon", shell_output("#{bin}/roused service --help")
  end
end
