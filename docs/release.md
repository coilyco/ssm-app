# Install and release

How `SSM.app` reaches a Mac, and what is still open.

## What the cask does

`Casks/ssm.rb` in `coilyco/homebrew-tap` downloads `SSM-<version>-universal.zip` from the GitHub release of this repo, checks its sha256, and installs `SSM.app` into the Homebrew appdir. It then clears `com.apple.quarantine` on the installed bundle.

- **Why the quarantine step.** The bundle is ad-hoc signed and not notarized, so Gatekeeper would refuse a quarantined copy. Notarizing needs an Apple Developer ID, which this repo does not have.
- **Why universal.** `build-app.sh` builds an arm64 slice and an x86_64 slice with SwiftPM and joins them with `lipo -create`, which needs no Xcode. `package.sh` reads `lipo -info` back and refuses a binary missing either arch, so the cask has no `depends_on arch` and installs on Apple silicon and Intel. Releases before this one ship `-arm64.zip` assets and keep their cask lines in the tap history.
- **Appdir.** A cask `app` stanza installs into the Homebrew appdir. Landing in `~/Applications` is a per-host setting, `HOMEBREW_CASK_OPTS=--appdir=$HOME/Applications`, converged by ansible and never by the cask.

## Cutting a release

Pushing a version tag cuts the release, so no Mac is involved (COI-5137). `.github/workflows/release.yml` runs on a hosted `macos-15` runner, because the build needs macOS and an AppKit link. Cross-compiling the x86_64 slice runs there too, with no Intel runner. It uses this repo's own token and no App key.

1. Push the tag from a clean `origin/main`: `git tag vX.Y.Z origin/main && git push origin vX.Y.Z`.
2. `just release x.y.z` builds and zips the app, creates the GitHub release at that commit, uploads the zip and its `.sha256`, and reads the zip back through its public URL. A release that already has assets is never overwritten.
3. The `ssm-cask` workflow in `coilyco/homebrew-tap` reads the latest release daily, and when the cask is behind it runs `just tap-cask x.y.z` from this repo and opens the pull request that points `Casks/ssm.rb` at it. Merging it updates an installed app on its next `brew upgrade`.

`just release x.y.z --dry-run` and `just tap-cask x.y.z --dry-run` still run by hand with a signed-in `gh`, and push nothing. A pull request touching the build runs the compile without publishing.

## Descriptions

The app reads and writes the SSM Description field, up to 1024 characters. A description edit on an existing parameter re-puts its value, which writes a new version.
