#!/usr/bin/env bash
# Open the homebrew-tap pull request that points Casks/ssm.rb at a release.
# Usage: tap-cask.sh <x.y.z> [--dry-run]. Reads the checksum from the release's .sha256.
# --dry-run renders the cask, diffs it against the tap's, and pushes nothing.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="${1:?usage: tap-cask.sh <x.y.z> [--dry-run]}"
dry=0
[ "${2:-}" = "--dry-run" ] && dry=1
tag="v${version}"
asset="SSM-${version}-universal.zip"

fail() { echo "tap-cask: $*" >&2; exit 1; }

gh release view "$tag" --repo coilyco/ssm-app > /dev/null 2>&1 || fail "$tag has no release, run release.sh first"
sum="$(gh release download "$tag" --repo coilyco/ssm-app --pattern "$asset.sha256" --output - | cut -d' ' -f1)" \
  || fail "the release has no $asset.sha256"
[[ "$sum" =~ ^[0-9a-f]{64}$ ]] || fail "unexpected checksum '$sum'"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
gh repo clone coilyco/homebrew-tap "$work/tap" -- -q
mkdir -p "$work/tap/Casks"
if [ "$dry" = 1 ]; then
  bash "$root/scripts/render-cask.sh" "$version" "$sum" "$work/rendered.rb"
  diff "$work/tap/Casks/ssm.rb" "$work/rendered.rb" && echo "dry run: the rendered cask matches the tap's"
  exit 0
fi
branch="ssm-cask-${version}"
git -C "$work/tap" switch -q -c "$branch"
bash "$root/scripts/render-cask.sh" "$version" "$sum" "$work/tap/Casks/ssm.rb"
git -C "$work/tap" add Casks/ssm.rb
git -C "$work/tap" commit -q -m "feat(ssm): point the ssm cask at ssm-app ${tag}"
git -C "$work/tap" push -q origin "$branch"
gh pr create --repo coilyco/homebrew-tap --head "$branch" --base main \
  --title "feat(ssm): point the ssm cask at ssm-app ${tag}" \
  --body "Casks/ssm.rb for ssm-app ${tag}, checksum ${sum}, rendered by ssm-app scripts/render-cask.sh."
