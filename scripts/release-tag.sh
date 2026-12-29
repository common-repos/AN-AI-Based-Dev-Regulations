#!/usr/bin/env bash
# Prints the tag of a platform's current version, or nothing when it is released already.
#
# Usage: scripts/release-tag.sh <platform>
set -euo pipefail
cd "$(dirname "$0")/.."

tag="$1-v$(cat "platforms/$1/VERSION")"
if [ -n "$(git ls-remote --tags origin "refs/tags/$tag")" ]; then
  echo "$tag exists already." >&2
  exit 0
fi
echo "$tag"
