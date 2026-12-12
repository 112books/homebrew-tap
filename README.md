# LinuxBCN Homebrew tap

Homebrew casks for the macOS apps made at [LinuxBCN](https://linuxbcn.com):

| Cask | What it is |
|---|---|
| `set-me-free` | Menu bar RAM monitor: memory pressure, top memory consumers, safe quitting and memory purge |
| `favaritz` | Favàritx Tallafoc: encrypted DNS, tracker blocking and a local DNS proxy with a system daemon |

## Set Me Free

```bash
brew install --cask 112books/tap/set-me-free
```

The fully qualified name matters: since Homebrew 6, casks from third-party taps are not
loaded until you trust them. This form trusts just this cask (Homebrew asks for a `y`). If
you prefer to do it once and for all:

```bash
brew tap 112books/tap
brew trust --tap 112books/tap
brew install --cask set-me-free
```

The app is signed ad hoc (no Apple Developer certificate), so macOS quarantines it on first
launch. Allow it once with `xattr -dr com.apple.quarantine /Applications/SetMeFree.app`, or
open **System Settings → Privacy & Security** and choose **Open Anyway**.

Update with `brew upgrade --cask set-me-free`.

## Favàritx Tallafoc

Not published yet: the first release is still pending, so the cask is not in the tap. It
will appear on its own as soon as the project publishes a release with a good zip.

```bash
brew install --cask 112books/tap/favaritz
```

**This one uses `sudo`.** Favàritx is not just an app: it installs a root DNS daemon
(`com.favaritx.dnsd`), adds pf anchors to `/etc/pf.conf` (a backup is kept as
`/etc/pf.conf.favaritx.bak`) and points the system DNS at `127.0.0.1`. The cask runs the
project's own `install.sh` with `root` privileges, and `brew uninstall --cask favaritz` runs
`uninstall.sh`, which restores the system DNS, unloads the daemon and removes the pf anchors.

Check what is installed and how the service is doing:

```bash
sudo cat /usr/local/etc/favaritx/installed
sudo launchctl print system/com.favaritx.dnsd | head -5
TOKEN=$(sudo cat /usr/local/etc/favaritx/api-token)
curl -s -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8471/api/status
```

## How the casks stay up to date

A scheduled GitHub Action pins each cask to the latest upstream release (version and
sha256), after checking that the published zip survives `unzip` with its code signature
intact — Homebrew extracts casks with `unzip`, and a zip with AppleDouble (`._*`) entries
breaks the ad hoc signature. A cask without an upstream release is not published.

## Trust

Casks are Ruby code, so since Homebrew 6.0.0 non-official taps are not loaded until you trust
them (`brew trust`), and `brew uninstall` revokes item-level trust. Trusting the whole tap,
or installing with the fully qualified name, is the simplest way to keep things working.

## Licence

MIT. The apps themselves are at [112books/set-me-free](https://github.com/112books/set-me-free)
and [112books/favaritx](https://github.com/112books/favaritx).