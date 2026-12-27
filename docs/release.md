# Install and release

How `SSM.app` reaches a Mac, and what is still open.

## What the cask does

`Casks/ssm.rb` in `coilyco/homebrew-tap` downloads `SSM-<version>-arm64.zip` from the GitHub release of this repo, checks its sha256, and installs `SSM.app` into the Homebrew appdir. It then clears `com.apple.quarantine` on the installed bundle.

- **Why the quarantine step.** The bundle is ad-hoc signed and not notarized, so Gatekeeper would refuse a quarantined copy. Notarizing needs an Apple Developer ID, which this repo does not have.
- **Why arm64 only.** SwiftPM builds the host architecture with Command Line Tools alone, and a universal build needs Xcode.
- **Appdir.** A cask `app` stanza installs into the Homebrew appdir. Landing in `~/Applications` is a per-host setting, `HOMEBREW_CASK_OPTS=--appdir=$HOME/Applications`, converged by ansible and never by the cask.

## Cutting a release

Pushing a version tag cuts the release, so no Mac is involved (COI-5137). `.github/workflows/release.yml` runs on a hosted `macos-15` arm64 runner, because the build needs macOS arm64 and an AppKit link.

1. Push the tag from a clean `origin/main`: `git tag vX.Y.Z origin/main && git push origin vX.Y.Z`.
2. The workflow mints an App token for `homebrew-tap` first, so a missing secret fails before anything is published. `COILYCO_OPS_APP_ID` and `COILYCO_OPS_APP_PRIVATE_KEY_BASE64` must reach this repo, and the App needs pull requests write on the tap.
3. `just release x.y.z` builds and zips the app, creates the GitHub release at that commit, uploads the zip and its `.sha256`, and reads the zip back through its public URL. A release that already has assets is never overwritten.
4. `just tap-cask x.y.z` opens the `homebrew-tap` pull request that points `Casks/ssm.rb` at it. Merging it updates an installed app on its next `brew upgrade`.

`just release x.y.z --dry-run` and `just tap-cask x.y.z --dry-run` still run by hand with a signed-in `gh`, and push nothing. A pull request touching the build runs the compile and the token step without publishing.

## Descriptions

The app reads and writes the SSM Description field, up to 1024 characters. A description edit on an existing parameter re-puts its value, which writes a new version.
