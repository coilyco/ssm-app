#!/usr/bin/env bash
# Cut a release, run by the release workflow. Usage: release.sh <x.y.z> [--dry-run]
# Builds and zips the app, creates the GitHub release at origin/main, uploads the zip
# and its sha256, then reads the zip back through its public URL.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="${1:?usage: release.sh <x.y.z> [--dry-run]}"
dry=0
[ "${2:-}" = "--dry-run" ] && dry=1
tag="v${version}"
repo=coilyco/ssm-app

fail() { echo "release: $*" >&2; exit 1; }

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version must be x.y.z, got '$version'"
git -C "$root" fetch -q origin main
[ -z "$(git -C "$root" status --porcelain)" ] || fail "the worktree is not clean"
sha="$(git -C "$root" rev-parse HEAD)"
[ "$sha" = "$(git -C "$root" rev-parse origin/main)" ] || fail "HEAD is not origin/main"

# A published asset is never overwritten. A release with assets is final, and one with
# none, left by an interrupted run at this same commit, is finished instead of redone.
have=-1
if gh release view "$tag" --repo "$repo" > /dev/null 2>&1; then
  have="$(gh release view "$tag" --repo "$repo" --json assets --jq '.assets | length')"
  [ "$have" = 0 ] || fail "$tag already has $have assets, cut a new version"
  cut="$(gh api "repos/$repo/commits/$tag" --jq .sha)"
  [ "$cut" = "$sha" ] || fail "$tag was cut at $cut, not $sha"
  echo "resuming $tag, it has no assets yet"
fi

zip="$(VERSION="$version" bash "$root/scripts/package.sh" | tail -1)"
sum="$(cut -d' ' -f1 "$zip.sha256")"
echo "built $zip sha256 $sum at $sha"
if [ "$dry" = 1 ]; then
  echo "dry run: would release $tag on $repo with $(basename "$zip") and its .sha256"
  exit 0
fi

if [ "$have" = -1 ]; then
  gh release create "$tag" "$zip" "$zip.sha256" --repo "$repo" --target "$sha" --title "SSM $tag" \
    --notes "$(basename "$zip") sha256 $sum, commit $sha"
else
  gh release upload "$tag" "$zip" "$zip.sha256" --repo "$repo"
fi

# An upload that exits 0 is a claim about sending, so read the zip back and compare.
url="$(gh release view "$tag" --repo "$repo" --json assets --jq ".assets[] | select(.name==\"$(basename "$zip")\") | .url")"
[ -n "$url" ] || fail "the zip is not on $tag"
back="$(curl -fsSL --max-time 120 "$url" | shasum -a 256 | cut -d' ' -f1)"
[ "$back" = "$sum" ] || fail "downloaded checksum $back does not match $sum"
echo "released $tag, asset read back and matched: $url"
