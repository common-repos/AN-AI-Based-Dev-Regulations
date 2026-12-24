#!/usr/bin/env bash
# On a pull request into a platform branch: a change to files/ or rules/ needs a new version with
# notes, because projects see a change only through a release.
#
# Usage: scripts/check-release.sh <platform> <base commit>
set -euo pipefail
cd "$(dirname "$0")/.."

platform="$1"
base="$2"
version="$(cat VERSION)"

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "VERSION must look like 1.2.3, not '$version'" >&2; exit 1; }
[ -f "rules/$platform.md" ] || { echo "rules/$platform.md is missing" >&2; exit 1; }
scripts/release-notes.sh "$version" >/dev/null

if git diff --quiet "$base" HEAD -- files rules; then
  echo "files/ and rules/ are unchanged: no new release needed."
  exit 0
fi
newest="$(git tag --list "$platform-v*" --sort=-version:refname | sed -n 1p)"
newest="${newest#"$platform-v"}"
[ -n "$newest" ] || { echo "First release: $platform-v$version"; exit 0; }
if [ "$version" = "$newest" ] || [ "$(printf '%s\n' "$newest" "$version" | sort -V | tail -n 1)" != "$version" ]; then
  echo "files/ or rules/ changed, so VERSION must go above $newest" >&2
  exit 1
fi
echo "Next release: $platform-v$version"
