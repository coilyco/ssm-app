# Install and release

How `SSM.app` reaches a Mac, and what is still open.

## What the cask does

`Casks/ssm.rb` in `coilyco/homebrew-tap` downloads `SSM-<version>-arm64.zip` from the GitHub release of this repo, checks its sha256, and installs `SSM.app` into the Homebrew appdir. It then clears `com.apple.quarantine` on the installed bundle.

- **Why the quarantine step.** The bundle is ad-hoc signed and not notarized, so Gatekeeper would refuse a quarantined copy. Notarizing needs an Apple Developer ID, which this repo does not have.
- **Why arm64 only.** SwiftPM builds the host architecture with Command Line Tools alone, and a universal build needs Xcode.
- **Appdir.** A cask `app` stanza installs into the Homebrew appdir. Landing in `~/Applications` is a per-host setting, `HOMEBREW_CASK_OPTS=--appdir=$HOME/Applications`, converged by ansible and never by the cask.

## Cutting a release

**No release can be cut today (COI-4976).** `just release` and `just tap-cask` still call Forgejo, which was deleted on 2026-11-01 (COI-3075). The installed cask and the published releases are unaffected.

The port has to keep these properties: a release is cut by hand on a Mac from a clean checkout at `origin/main`, the zip and its sha256 are read back through their public URL, and a release that already has assets is never overwritten. Kai chose the hand cut over a macOS runner or GitHub Actions.

## Descriptions

The app reads and writes the SSM Description field, up to 1024 characters. A description edit on an existing parameter re-puts its value, which writes a new version.
