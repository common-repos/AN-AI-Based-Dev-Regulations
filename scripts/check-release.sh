#!/usr/bin/env bash
# A change to what a project receives needs a new version with notes, because projects see
# a change only through a release. A shared rule reaches every platform, so it needs a new
# version in each. Compares every platform with its newest release tag.
#
# Usage: scripts/check-release.sh
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
problems=0
problem() {
  echo "$1" >&2
  problems=1
}

for folder in platforms/*/; do
  platform="$(basename "$folder")"
  version="$(cat "platforms/$platform/VERSION")"
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { problem "$platform: VERSION must look like 1.2.3, not '$version'"; continue; }
  scripts/release-notes.sh "$platform" "$version" >/dev/null || { problems=1; continue; }

  newest="$(git tag --list "$platform-v*" --sort=-version:refname | sed -n 1p)"
  [ -n "$newest" ] || { echo "First release: $platform-v$version"; continue; }
  mkdir -p "$TMP/$platform/old"
  scripts/build-release.sh "$platform" "$TMP/$platform/new"
  git archive "$newest" rules files | tar -x -C "$TMP/$platform/old"
  if diff -r "$TMP/$platform/old/rules" "$TMP/$platform/new/rules" >/dev/null &&
    diff -r "$TMP/$platform/old/files" "$TMP/$platform/new/files" >/dev/null; then
    echo "$platform: same as $newest, no new release needed."
    continue
  fi
  newest="${newest#"$platform-v"}"
  if [ "$version" = "$newest" ] || [ "$(printf '%s\n' "$newest" "$version" | sort -V | tail -n 1)" != "$version" ]; then
    problem "$platform: what a project receives changed, so platforms/$platform/VERSION must go above $newest"
    continue
  fi
  echo "Next release: $platform-v$version"
done
exit "$problems"
