# Homebrew Tap

Personal Homebrew tap for zhyu packages.

## Waymark

Install the latest Waymark nightly build:

```sh
brew install zhyu/tap/waymark
```

Or tap the repository first:

```sh
brew tap zhyu/tap
brew install waymark
```

## ccstatusline-native

Install the latest verified ccstatusline-native nightly build:

```sh
brew install zhyu/tap/ccstatusline-native
```

The tap's updater workflow verifies the published archive checksum before it
commits a formula change. It runs manually from GitHub Actions.

## Roused

Install the latest verified Roused nightly build:

```sh
brew install zhyu/tap/roused
```

The formula installs a starter configuration at
`$(brew --prefix)/etc/roused/roused.toml`. Edit and validate it, then install
Roused as a LaunchDaemon:

```sh
prefix="$(brew --prefix)"
roused check-config "$prefix/etc/roused/roused.toml"
sudo "$prefix/opt/roused/bin/roused" service install \
  --config "$prefix/etc/roused/roused.toml" \
  --log-dir "$prefix/var/log/roused" \
  --program "$prefix/opt/roused/bin/roused"
```

The service starts at boot, before login, and runs as your user rather than
root. Homebrew does not manage it; do not use `brew services`. Manage it with
`roused service status` and `roused service restart`, or with
`sudo roused service stop`, `start`, and `uninstall`.

Upgrades preserve the configuration. The formula checks it with the new Roused
binary, so an invalid configuration must be corrected before an upgrade can
complete. An upgrade does not restart Roused:

```sh
brew update && brew upgrade roused
"$(brew --prefix)/opt/roused/bin/roused" service restart
```

Run `sudo roused service uninstall` before `brew uninstall roused`.
Logs are written under `$(brew --prefix)/var/log/roused`.
