cask "favaritz" do
  # publish-tap.sh reescriu aquests dos valors amb els de l'última release.
  version "1.1.1"
  sha256 "eebbd204d8e05ce185abfd82b912ee18294b9e2c59d606a225ecf60d68a788b3"

  url "https://github.com/112books/favaritx/releases/download/v#{version}/Favaritz-#{version}.zip"
  name "Favàritx Tallafoc"
  desc "DNS firewall for macOS: encrypted DNS, tracker blocking and a local DNS proxy"
  homepage "https://github.com/112books/favaritx"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  # The download arrives quarantined. install.sh runs the DNS daemon as root, and Gatekeeper
  # cannot show an answerable dialog in that context: it kills the process (exit 137) and
  # leaves the installation half-done. Strip the flag before the privileged script runs.
  preflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{staged_path}}"],
        must_succeed: false
  end

  # The archive ships install.sh, which needs root: it installs the DNS daemon, its
  # LaunchDaemon, the pf anchors and the app in /Applications. Homebrew runs `installer`
  # scripts unsandboxed and allows `sudo`, so this is the supported way to do it.
  installer script: {
    executable: "install.sh",
    sudo:       true,
  }

  # uninstall.sh restores the system DNS, unloads the daemon and removes the pf anchors.
  uninstall quit:   "com.joan.favaritx",
            script: {
              executable: "uninstall.sh",
              sudo:       true,
            }

  caveats <<~EOS
    Favàritx installs a root DNS daemon (com.favaritx.dnsd), adds pf anchors to
    /etc/pf.conf (a backup is kept as /etc/pf.conf.favaritx.bak) and points the system
    DNS at 127.0.0.1, so installing and uninstalling use sudo.

    Installed build:   sudo cat /usr/local/etc/favaritx/installed
    Service state:     sudo launchctl print system/com.favaritx.dnsd | head -5
    Local DNS status:  TOKEN=$(sudo cat /usr/local/etc/favaritx/api-token)
                       curl -s -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8471/api/status

    brew uninstall --cask favaritz restores the system DNS and stops the service.
    The configuration in /usr/local/etc/favaritx is kept on purpose.
  EOS
end
