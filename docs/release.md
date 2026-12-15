# Install and release

How `SSM.app` reaches a Mac, and what is still open.

## What the cask does

`Casks/ssm.rb` in `coilyco/homebrew-tap` downloads `SSM-<version>-arm64.zip` from the GitHub release of this repo, checks its sha256, and installs `SSM.app` into the Homebrew appdir. It then clears `com.apple.quarantine` on the installed bundle.

- **Why the quarantine step.** The bundle is ad-hoc signed and not notarized, so Gatekeeper would refuse a quarantined copy. Notarizing needs an Apple Developer ID, which this repo does not have.
- **Why arm64 only.** SwiftPM builds the host architecture with Command Line Tools alone, and a universal build needs Xcode.
- **Appdir.** A cask `app` stanza installs into the Homebrew appdir. Landing in `~/Applications` is a per-host setting, `HOMEBREW_CASK_OPTS=--appdir=$HOME/Applications`, converged by ansible and never by the cask.

## Cutting a release

A release is cut by hand on a Mac from a clean checkout at `origin/main`. Kai chose that over a macOS runner or GitHub Actions, and the build needs macOS arm64 and an AppKit link, so nothing else can cut one today.

1. `just release x.y.z --dry-run` builds and zips the app and stops.
2. `just release x.y.z` creates the GitHub release `vx.y.z` at that commit with `gh`, uploads the zip and its `.sha256`, and reads the zip back through its public URL. A release that already has assets is never overwritten, and one with none at the same commit is finished instead of redone.
3. `just tap-cask x.y.z` opens the `homebrew-tap` pull request that points `Casks/ssm.rb` at it, reading the checksum from the release. Add `--dry-run` to render the cask and diff it against the tap's with nothing pushed. Merging that pull request is what updates an installed app on its next `brew upgrade`.

Both scripts use `gh` against GitHub and need a signed-in `gh`. Forgejo is gone (COI-3075).

## Descriptions

The app reads and writes the SSM Description field, up to 1024 characters. A description edit on an existing parameter re-puts its value, which writes a new version.
