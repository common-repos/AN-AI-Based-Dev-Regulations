#!/usr/bin/env bash
# Prints the tag to release from the current commit, or nothing when no release is due.
#
# Usage: scripts/release-tag.sh <branch name>
set -euo pipefail
cd "$(dirname "$0")/.."

platform="$1"
# Work branches have no rule file of their own name.
if [ ! -f VERSION ] || [ ! -f "rules/$platform.md" ]; then
  echo "$platform is not a platform branch." >&2
  exit 0
fi
tag="$platform-v$(cat VERSION)"
if [ -n "$(git ls-remote --tags origin "refs/tags/$tag")" ]; then
  echo "$tag exists already." >&2
  exit 0
fi
echo "$tag"
